#!/usr/bin/env python3
"""Finite numerical checks for the Round 1 memo of claude-opus-5.5-a.

Run with:  python3 -B round1_claude-opus-a_checks.py   (never with -O; needs NumPy)
Tolerances: sampled ratios that tend to an exact bound of 1 as y -> 0 are
compared with relative tolerance 1e-5 (double-precision conditioning).

Every check is a finite or sampled computation. It supports NUM labels
in the memo; it does not prove any statement quantified over all
parameters.
"""
import itertools
import math
import sys

import numpy as np

TWO_PI = 2.0 * math.pi
rng = np.random.default_rng(20261201)
FAIL = []


def check(name, ok, detail=""):
    status = "PASS" if ok else "FAIL"
    print(f"[{status}] {name} {detail}")
    if not ok:
        FAIL.append(name)


def dT(y):
    """Flat distance from y in R^d to 0 in T^d."""
    r = y - np.round(y)
    return float(np.linalg.norm(r))


# ---------------------------------------------------------------------------
# Degree 0: twisted graph boundary, Laplacian, filling, harmonic form Q.
# A graph is (n_vertices, edges) with edges (s, t, alpha) and alpha in Z^d.
# Convention: boundary of edge e is  e_t - h_e e_s,  h_e = exp(2 pi i <alpha_e, y>).
# ---------------------------------------------------------------------------

def boundary1(n, edges, y):
    D = np.zeros((n, len(edges)), dtype=complex)
    for j, (s, t, a) in enumerate(edges):
        h = np.exp(1j * TWO_PI * float(np.dot(a, y)))
        D[t, j] += 1.0
        D[s, j] -= h
    return D


def lap0(n, edges, y):
    D = boundary1(n, edges, y)
    return D @ D.conj().T


def fill_sq(n, edges, y, z):
    L = lap0(n, edges, y)
    return float(np.real(np.vdot(z, np.linalg.solve(L, z))))


def Qform(n, edges, xi):
    """Q(xi) = min_f sum_e (f(t) - f(s) - <alpha_e, xi>)^2 and minimiser f."""
    m = len(edges)
    B = np.zeros((m, n))
    rhs = np.zeros(m)
    for j, (s, t, a) in enumerate(edges):
        B[j, t] += 1.0
        B[j, s] -= 1.0
        rhs[j] = float(np.dot(a, xi))
    f, *_ = np.linalg.lstsq(B, rhs, rcond=None)
    res = B @ f - rhs
    return float(res @ res), f


def Qmatrix(n, edges, d):
    E = np.eye(d)
    M = np.zeros((d, d))
    for i in range(d):
        for j in range(d):
            M[i, j] = 0.25 * (Qform(n, edges, E[i] + E[j])[0]
                              - Qform(n, edges, E[i] - E[j])[0])
    return M


def Qmin(n, edges, y, Qm):
    """min over lifts of Q; search the nearest 3^d lifts (enough near y)."""
    base = y - np.round(y)
    d = len(y)
    best = math.inf
    for shift in itertools.product((-1, 0, 1), repeat=d):
        xi = base + np.array(shift, dtype=float)
        best = min(best, float(xi @ Qm @ xi))
    return best


def random_voltage_graph(n, extra, d):
    """Random connected multigraph with a spanning path and random voltages.
    Rejects samples whose cycle classes do not generate Z^d."""
    while True:
        edges = []
        perm = rng.permutation(n)
        for i in range(n - 1):
            edges.append((int(perm[i]), int(perm[i + 1]), np.zeros(d, dtype=int)))
        for _ in range(extra):
            s, t = (int(v) for v in rng.integers(0, n, size=2))
            a = rng.integers(-2, 3, size=d)
            edges.append((s, t, a))
        # Tree edges carry voltage 0, so cycle classes are the non-tree voltages.
        G = np.array([e[2] for e in edges[n - 1:]]).T  # d x b
        if G.size and np.linalg.matrix_rank(G) == d:
            # check generation of Z^d via Smith form gcd of maximal minors
            minors = []
            for cols in itertools.combinations(range(G.shape[1]), d):
                minors.append(int(round(np.linalg.det(G[:, cols]))))
            if math.gcd(*minors) == 1:
                return edges, G


def express_basis(G):
    """Integer matrix m (d x b) with G m^T ... i.e. e_j = sum_i m[j,i] gamma_i.
    Small brute-force search over coefficients in [-3,3]; returns None if not found."""
    d, b = G.shape
    rows = []
    for j in range(d):
        target = np.eye(d, dtype=int)[j]
        found = None
        best = None
        for coeffs in itertools.product(range(-3, 4), repeat=b):
            c = np.array(coeffs)
            if np.array_equal(G @ c, target):
                if best is None or np.abs(c).sum() < best:
                    best = np.abs(c).sum()
                    found = c
        if found is None:
            return None
        rows.append(found)
    return np.array(rows)


def degree0_checks():
    print("\n== Degree 0: explicit two-sided bounds and asymptotics ==")
    worst_lower_ratio = math.inf  # (Fill^2 * (2pi)^2 Qmin)  must be >= 1
    worst_lam_ratio = math.inf    # lam_min / lower bound    must be >= 1
    worst_up_ratio = math.inf     # upper bound / lam_min    must be >= 1
    worst_small = [math.inf, math.inf]  # same two ratios for dT(y) < 1e-2
    tested = 0
    for trial in range(40):
        d = int(rng.integers(1, 4))
        n = int(rng.integers(1, 6))
        extra = int(rng.integers(d, d + 3))
        edges, G = random_voltage_graph(n, extra, d)
        if G.shape[1] > 5:
            continue
        m = express_basis(G)
        if m is None:
            continue
        M = math.sqrt(float(sum(np.abs(row).sum() ** 2 for row in m)))
        Qm = Qmatrix(n, edges, d)
        for _ in range(60):
            y = rng.uniform(-0.5, 0.5, size=d)
            if rng.random() < 0.5:
                y = y * 10.0 ** (-rng.uniform(1, 4))
            if dT(y) < 1e-12:
                continue
            L = lap0(n, edges, y)
            lam = float(np.linalg.eigvalsh(L)[0])
            ea = np.zeros(n, dtype=complex)
            ea[0] = 1.0
            F2 = fill_sq(n, edges, y, ea)
            qmin = Qmin(n, edges, y, Qm)
            r_low = F2 * TWO_PI ** 2 * qmin
            r_up = (TWO_PI ** 2 * qmin / n) / lam
            if dT(y) >= 1e-2:  # well conditioned: strict tolerance
                worst_lower_ratio = min(worst_lower_ratio, r_low)
                worst_up_ratio = min(worst_up_ratio, r_up)
            else:              # lam_min ~ dT^2 near 1e-8 or below: rounding only
                worst_small[0] = min(worst_small[0], r_low)
                worst_small[1] = min(worst_small[1], r_up)
            lower = 4.0 * dT(y) ** 2 / (n ** 2 * M ** 2)
            worst_lam_ratio = min(worst_lam_ratio, lam / lower)
            tested += 1
    check("Fill(e_a)^2 >= 1/((2pi)^2 Qmin(y)), dT >= 1e-2", worst_lower_ratio >= 1 - 1e-9,
          f"min ratio {worst_lower_ratio:.9f} ({tested} samples in total)")
    check("lam_min >= 4 dT^2/(|V|^2 M^2)", worst_lam_ratio >= 1 - 1e-9,
          f"min ratio {worst_lam_ratio:.4f} (sharpness slack factor)")
    check("lam_min <= (2pi)^2 Qmin/|V|, dT >= 1e-2", worst_up_ratio >= 1 - 1e-9,
          f"min ratio {worst_up_ratio:.9f}")
    # For dT < 1e-2 both ratios tend to the exact value 1 while lam_min is
    # O(dT^2); solve/eigvalsh rounding then dominates the 1e-9 level.
    check("same two bounds for dT < 1e-2 (rounding tolerance 1e-5)",
          min(worst_small) >= 1 - 1e-5,
          f"min ratios {worst_small[0]:.9f}, {worst_small[1]:.9f}")

    # Asymptotic constant: Fill(z)^2 * (2pi)^2 Q(xi) -> |eps(z)|^2, with no |V|^2.
    edges = [(0, 0, np.array([1, 0])), (1, 1, np.array([0, 1])),
             (0, 1, np.array([0, 0]))]  # barbell with two loops
    n = 2
    for xi in (np.array([1.0, 0.0]), np.array([0.6, 0.8]), np.array([0.0, 1.0])):
        t = 1e-4
        y = t * xi
        ea = np.array([1.0, 0.0], dtype=complex)
        val = fill_sq(n, edges, y, ea) * TWO_PI ** 2 * Qform(n, edges, y)[0]
        check("barbell: Fill(e_a)^2 (2pi)^2 Q -> 1 (no |V|^2 factor)",
              abs(val - 1.0) < 1e-3, f"xi={xi}, value {val:.6f}, brief predicts 1/|V|^2 = 0.25")
    # W-symmetry: Q = identity, but Fill(e_a) is not swap invariant.
    y = np.array([0.1, 0.3])
    a = fill_sq(n, edges, y, np.array([1.0, 0.0], dtype=complex))
    b = fill_sq(n, edges, y[::-1], np.array([1.0, 0.0], dtype=complex))
    check("barbell: Q(xi)=|xi|^2", np.allclose(Qmatrix(n, edges, 2), np.eye(2)))
    check("barbell: swap in W=Aut(Z^2,Q) does not preserve exact Fill(e_a)",
          abs(a - b) > 1e-3, f"Fill^2(y)={a:.6f}, Fill^2(swap y)={b:.6f}")

    # Dipole: two-vertex cycle with voltages (0, 1): Fill(e_a - e_b) == 1, R_eff = 1/2.
    edges = [(0, 1, np.array([0])), (0, 1, np.array([1]))]
    z = np.array([1.0, -1.0], dtype=complex)
    vals = [fill_sq(2, edges, np.array([y]), z) for y in (1e-6, 1e-3, 0.1, 0.37, 0.5)]
    check("2-cycle dipole: Fill^2 == 1 for all y != 0 (R_eff = 1/2)",
          max(abs(v - 1.0) for v in vals) < 1e-5, f"values {np.round(vals, 9)}")
    # Other integer voltages k: limit as y->0.
    for k in (2, 3, -1):
        edges_k = [(0, 1, np.array([0])), (0, 1, np.array([k]))]
        v = fill_sq(2, edges_k, np.array([1e-6]), z)
        check(f"2-cycle dipole voltage {k}: limit is not R_eff=1/2",
              abs(v - 0.5) > 1e-3, f"Fill^2 at y=1e-6: {v:.6f}")
    # Gauge dependence: voltages (0,1) -> (1,2) differ by the integer coboundary
    # beta(b) - beta(a) = 1.  Fill(e_a) is unchanged, the dipole limit moves 1 -> 5.
    edges_g = [(0, 1, np.array([1])), (0, 1, np.array([2]))]
    ea = np.array([1.0, 0.0], dtype=complex)
    y = np.array([0.23])
    check("gauge: Fill(e_a) invariant under integer coboundary",
          abs(fill_sq(2, edges, y, ea) - fill_sq(2, edges_g, y, ea)) < 1e-9)
    v = fill_sq(2, edges_g, np.array([1e-5]), z)
    check("gauge: dipole limit changes from 1 to 5", abs(v - 5.0) < 1e-3,
          f"Fill^2(e_a - e_b) at y=1e-5 with voltages (1,2): {v:.6f}")
    # Limit formula R_eff + |<z,phi_xi>|^2 / Q(xi) and direction dependence, d=2.
    edges = [(0, 1, np.array([0, 0])), (0, 1, np.array([1, 0])),
             (1, 2, np.array([0, 0])), (1, 2, np.array([0, 1])),
             (0, 2, np.array([0, 0]))]
    n = 3
    z = np.array([1.0, -1.0, 0.0], dtype=complex)
    Lu = lap0(n, edges, np.zeros(2)).real
    Reff = float(np.real(z @ np.linalg.pinv(Lu) @ z))
    lims = []
    for theta in (0.0, 0.7, 1.3, 2.2):
        xi = np.array([math.cos(theta), math.sin(theta)])
        v = fill_sq(n, edges, 1e-5 * xi, z)
        Qv, f = Qform(n, edges, xi)
        pred = Reff + float(np.dot(z.real, f)) ** 2 / Qv
        lims.append(v)
        check("dipole limit = R_eff + <z,phi_xi>^2/Q(xi)", abs(v - pred) < 1e-4,
              f"theta={theta}: Fill^2={v:.6f}, predicted {pred:.6f}, R_eff={Reff:.6f}")
    check("dipole limit depends on direction (d=2)", max(lims) - min(lims) > 1e-3,
          f"range {min(lims):.6f}..{max(lims):.6f}")


# ---------------------------------------------------------------------------
# Product torus T^d: twisted cellular complex is the Koszul complex of
# u_j = z_j - 1; every Hodge Laplacian equals |u|^2 Id.
# ---------------------------------------------------------------------------

def koszul_complex(u):
    d = len(u)
    basis = {k: list(itertools.combinations(range(d), k)) for k in range(d + 1)}
    idx = {k: {s: i for i, s in enumerate(basis[k])} for k in basis}
    bd = {}
    for k in range(1, d + 1):
        D = np.zeros((len(basis[k - 1]), len(basis[k])), dtype=complex)
        for j, S in enumerate(basis[k]):
            for pos, i in enumerate(S):
                T = S[:pos] + S[pos + 1:]
                D[idx[k - 1][T], j] += (-1) ** pos * u[i]
        bd[k] = D
    return basis, bd


def torus_checks():
    print("\n== Product torus: all-degree Koszul identity ==")
    ok = True
    for d in (2, 3, 4):
        for _ in range(20):
            y = rng.uniform(-0.5, 0.5, size=d)
            u = np.exp(1j * TWO_PI * y) - 1.0
            basis, bd = koszul_complex(u)
            s2 = float(np.sum(np.abs(u) ** 2))
            for k in range(d + 1):
                nk = len(basis[k])
                L = np.zeros((nk, nk), dtype=complex)
                if k + 1 <= d:
                    L += bd[k + 1] @ bd[k + 1].conj().T
                if k >= 1:
                    L += bd[k].conj().T @ bd[k]
                if not np.allclose(L, s2 * np.eye(nk)):
                    ok = False
            for k in range(2, d + 1):
                if not np.allclose(bd[k - 1] @ bd[k], 0):
                    ok = False
    check("T^d twisted Hodge Laplacian = b_1(y)^2 Id in every degree", ok)


# ---------------------------------------------------------------------------
# Heisenberg presentation 2-complex <a,b,c | [a,b]c^-1, [a,c], [b,c]>,
# character a->u, b->v, c->1.  Rows of d2 are Fox derivatives.
# ---------------------------------------------------------------------------

def heis(y):
    u = np.exp(1j * TWO_PI * y[0])
    v = np.exp(1j * TWO_PI * y[1])
    d2 = np.array([[1 - v, u - 1, -1.0],
                   [0, 0, u - 1],
                   [0, 0, v - 1]], dtype=complex)  # row i = image of 2-cell i
    d1 = np.array([u - 1, v - 1, 0.0], dtype=complex)  # C_1 -> C_0
    return d1, d2


def smallest_nonzero_sv(A, tol=1e-13):
    s = np.linalg.svd(A, compute_uv=False)
    s = s[s > tol * max(1.0, s[0])]
    return float(s[-1])


def heisenberg_checks():
    print("\n== Heisenberg presentation complex, degree 1 ==")
    ok_chain = True
    ok_closed = True
    ratios = []
    for _ in range(400):
        y = rng.uniform(-0.5, 0.5, size=2)
        if rng.random() < 0.5:
            y *= 10.0 ** (-rng.uniform(1, 2.5))  # keep s^4 above double-precision noise
        d1, d2 = heis(y)
        if not np.allclose(d2 @ d1, 0):
            ok_chain = False
        s2 = float(np.sum(np.abs(d1) ** 2))
        lam = np.sort(np.linalg.eigvalsh(d2 @ d2.conj().T))
        lam_nz = lam[-2:]  # rank of d2 is 2 for y != 0
        pred_minus = ((1 + 2 * s2) - math.sqrt(1 + 4 * s2)) / 2
        pred_plus = ((1 + 2 * s2) + math.sqrt(1 + 4 * s2)) / 2
        if s2 > 1e-10:
            # Compare the stable product form for the small eigenvalue.
            small = s2 ** 2 / pred_plus
            if not (abs(lam_nz[-1] - pred_plus) < 1e-9 * pred_plus
                    and abs(lam_nz[0] - small) < 1e-7 * small + 1e-15):
                ok_closed = False
            sigma = math.sqrt(lam_nz[0])
            ratios.append(sigma / s2)
        del pred_minus
    check("Heisenberg: d1 d2 = 0", ok_chain)
    check("Heisenberg: nonzero eig(d2 d2*) = ((1+2s^2) +- sqrt(1+4s^2))/2", ok_closed)
    check("Heisenberg: s^2/sqrt(17) <= sigma+_min(d2) <= s^2",
          min(ratios) >= 1 / math.sqrt(17) - 1e-9 and max(ratios) <= 1 + 1e-9,
          f"ratio range {min(ratios):.4f}..{max(ratios):.4f}")
    # Ray exponents: log-log slope of sigma+_min(d2) along rays.
    for xi in (np.array([1.0, 0.0]), np.array([0.6, 0.8]), np.array([-0.3, 1.0])):
        ts = np.array([1e-2, 1e-3])
        sig = [smallest_nonzero_sv(heis(t * xi)[1]) for t in ts]
        slope = math.log(sig[0] / sig[1]) / math.log(ts[0] / ts[1])
        check("Heisenberg ray exponent of sigma+_min(d2) = 2", abs(slope - 2) < 0.02,
              f"xi={xi}, slope {slope:.4f}")
    # Comparison: torus presentation <a,b|[a,b]> has exponent 1.
    for xi in (np.array([1.0, 0.0]), np.array([0.6, 0.8])):
        ts = np.array([1e-2, 1e-3])
        sig = []
        for t in ts:
            u = np.exp(1j * TWO_PI * t * xi[0])
            v = np.exp(1j * TWO_PI * t * xi[1])
            sig.append(smallest_nonzero_sv(np.array([[1 - v, u - 1]])))
        slope = math.log(sig[0] / sig[1]) / math.log(ts[0] / ts[1])
        check("Torus ray exponent of sigma+_min(d2) = 1", abs(slope - 1) < 0.02,
              f"xi={xi}, slope {slope:.4f}")


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Do not run with -O.")
    degree0_checks()
    torus_checks()
    heisenberg_checks()
    print(f"\n{len(FAIL)} failures")
    sys.exit(1 if FAIL else 0)
