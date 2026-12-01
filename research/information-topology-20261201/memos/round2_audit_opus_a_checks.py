"""Round 2 audit checks (claude-opus-5.5-a).

Run with the arithscope interpreter:
    ~/mamba/envs/arithscope/bin/python -I round2_audit_opus_a_checks.py

Checks:
  C1  chain-level identity d/dt boundary(t xi) = 2 pi i (. cap phi_xi) on an ordered
      simplicial torus (3x3 grid), plus boundary(y)^2 = 0.
  C2  the same homology-level map computed from the Fox (CW) torus agrees with C1
      under the Kronecker pairing (independent model).
  C3  first-order Schur law: lambda_min(Delta_k(t xi)) / t^2 -> mu_k(xi) for the torus
      (non-resonant) and Heisenberg (resonant in degree 1, mu_1 = 0, lambda ~ t^4).
  C4  exact c-dimensional box covariance bound |cov| <= (2^c - 1)/(3 p l) for random
      moving shifts, c = 1, 2, 3, computed with exact interval arithmetic.
  C5  curved example F = t1 + 1/t1 + t2 + 1/t2 - 1: critical values, zero at (1/3, 0),
      vanishing slope and non-zero second derivative of the graph y1(y2).
"""
import itertools
import math
import random
from fractions import Fraction

import numpy as np
import sympy as sp

TWO_PI_I = 2j * math.pi
FAIL = []


def check(name, ok, detail=""):
    print(("PASS " if ok else "FAIL ") + name + (f"  [{detail}]" if detail else ""))
    if not ok:
        FAIL.append(name)


# ---------------------------------------------------------------- C1: simplicial torus
def grid_torus(n=3):
    """Ordered simplicial torus: vertices (i,j) mod n, global order i*n+j.
    Returns vertices, edges, triangles (sorted tuples) and the Z^2 marking g(edge)."""
    idx = lambda i, j: (i % n) * n + (j % n)
    pos = {idx(i, j): np.array([i, j]) for i in range(n) for j in range(n)}
    tris, edges = set(), {}
    for i in range(n):
        for j in range(n):
            for tri in ([(i, j), (i + 1, j), (i + 1, j + 1)], [(i, j), (i, j + 1), (i + 1, j + 1)]):
                # geometric lifts of the three corners in R^2
                lifts = {idx(*p): np.array(p) for p in tri}
                key = tuple(sorted(lifts))
                tris.add(key)
                for a, b in itertools.combinations(key, 2):
                    # g = (lift(b) - lift(a) - (pos(b) - pos(a))) / n : cover shift of edge a->b
                    g = (lifts[b] - lifts[a] - (pos[b] - pos[a])) // n
                    if (a, b) in edges:
                        assert (edges[(a, b)] == g).all(), "inconsistent marking"
                    edges[(a, b)] = g
    V = sorted(pos)
    E = sorted(edges)
    T = sorted(tris)
    return V, E, T, edges


def simplicial_boundaries(V, E, T, g, y):
    """Twisted boundaries with lifts anchored at vertex 0 of each simplex."""
    ch = lambda vec: np.exp(TWO_PI_I * float(np.dot(y, vec)))
    vi = {v: k for k, v in enumerate(V)}
    ei = {e: k for k, e in enumerate(E)}
    d1 = np.zeros((len(V), len(E)), complex)
    for k, (a, b) in enumerate(E):
        d1[vi[b], k] += ch(g[(a, b)])
        d1[vi[a], k] -= 1
    d2 = np.zeros((len(E), len(T)), complex)
    for k, (a, b, c) in enumerate(T):
        d2[ei[(b, c)], k] += ch(g[(a, b)])  # face d0, shifted by the holonomy of [v0 v1]
        d2[ei[(a, c)], k] -= 1  # face d1
        d2[ei[(a, b)], k] += 1  # face d2
    return d1, d2


def hatcher_cap(V, E, T, g, xi):
    """sigma cap phi = phi(sigma|[v0 v1]) sigma|[v1..vk], phi(e) = <xi, g(e)>."""
    vi = {v: k for k, v in enumerate(V)}
    ei = {e: k for k, e in enumerate(E)}
    phi = lambda e: float(np.dot(xi, g[e]))
    c1 = np.zeros((len(V), len(E)))
    for k, (a, b) in enumerate(E):
        c1[vi[b], k] = phi((a, b))
    c2 = np.zeros((len(E), len(T)))
    for k, (a, b, c) in enumerate(T):
        c2[ei[(b, c)], k] = phi((a, b))
    return c1, c2


V, E, T, g = grid_torus(3)
rng = np.random.default_rng(20261201)
for trial in range(5):
    y = rng.normal(size=2)
    d1, d2 = simplicial_boundaries(V, E, T, g, y)
    check(f"C1 boundary^2=0 at random y #{trial}", np.abs(d1 @ d2).max() < 1e-12)
for trial in range(5):
    xi = rng.normal(size=2)
    h = 1e-6
    p1, p2 = simplicial_boundaries(V, E, T, g, h * xi)
    m1, m2 = simplicial_boundaries(V, E, T, g, -h * xi)
    D1, D2 = (p1 - m1) / (2 * h), (p2 - m2) / (2 * h)
    c1, c2 = hatcher_cap(V, E, T, g, xi)
    err = max(np.abs(D1 - TWO_PI_I * c1).max(), np.abs(D2 - TWO_PI_I * c2).max())
    check(f"C1 d/dt boundary = 2 pi i cap, xi #{trial}", err < 1e-6, f"err={err:.1e}")


# ---------------------------------------------------------------- C2: Fox torus vs simplicial
def null_space(A, tol=1e-9):
    u, s, vh = np.linalg.svd(A)
    r = int((s > tol).sum())
    return vh[r:].conj().T


d1_0, d2_0 = simplicial_boundaries(V, E, T, g, np.zeros(2))
fund = null_space(d2_0)  # fundamental class (one column)
check("C2 simplicial H_2 has rank 1", fund.shape[1] == 1)
fund = fund[:, 0] / fund[np.argmax(np.abs(fund[:, 0])), 0]


def cocycle(j):
    """simplicial 1-cocycle phi_{e_j}(edge) = g(edge)_j (represents the dual of loop j)"""
    return np.array([float(g[e][j]) for e in E])


Msimp = np.zeros((2, 2), complex)
for k in range(2):
    xi = np.eye(2)[k]
    _, c2 = hatcher_cap(V, E, T, g, xi)
    cz = TWO_PI_I * (c2 @ fund)
    for j in range(2):
        Msimp[j, k] = cocycle(j) @ cz
# Fox torus <a,b|[a,b]>: row of d2 = (1 - v, u - 1); derivative at 0 in direction xi
Mfox = np.zeros((2, 2), complex)
for k in range(2):
    xi = np.eye(2)[k]
    dz = TWO_PI_I * np.array([-xi[1], xi[0]])  # c_xi[T] in basis (a, b)
    for j in range(2):
        Mfox[j, k] = dz[j]  # <a^*,.>, <b^*,.>
same = np.allclose(Msimp, Mfox) or np.allclose(Msimp, -Mfox)
check("C2 Fox-CW and simplicial c_xi agree up to orientation", same,
      f"simp/(2pi i)={np.round(Msimp / TWO_PI_I, 6).real.tolist()}")


# ---------------------------------------------------------------- C3: first-order law
def hodge_min(dk, dk1):
    L = dk.conj().T @ dk + dk1 @ dk1.conj().T
    return np.linalg.eigvalsh(L)[0]


def torus_cw(y):
    u, v = np.exp(TWO_PI_I * y[0]), np.exp(TWO_PI_I * y[1])
    d1 = np.array([[u - 1, v - 1]])
    d2 = np.array([[1 - v], [u - 1]])
    return d1, d2


def heis_cw(y):
    u, v = np.exp(TWO_PI_I * y[0]), np.exp(TWO_PI_I * y[1])
    d1 = np.array([[u - 1, v - 1, 0]])
    d2 = np.array([[1 - v, u - 1, -1], [0, 0, u - 1], [0, 0, v - 1]]).T  # columns = 2-cells
    return d1, d2


def first_order_mu(cx, xi, k=1):
    """Schur reduction: mu = min eig of R^*R with R h = (P_{(im d_k)^perp} d_k' h,
    P_{(im d_{k+1}^*)^perp} (d_{k+1}')^* h) on H_k = ker Delta_k(0)."""
    h = 1e-6
    d1p, d2p = cx(h * xi)
    d1m, d2m = cx(-h * xi)
    D1, D2 = (d1p - d1m) / (2 * h), (d2p - d2m) / (2 * h)
    d1, d2 = cx(np.zeros(2))
    L0 = d1.conj().T @ d1 + d2 @ d2.conj().T
    w, U = np.linalg.eigh(L0)
    H = U[:, w < 1e-9]
    def perp_proj(A):  # projector onto (im A)^perp
        Q = null_space(A.conj().T)
        return Q @ Q.conj().T
    R1 = perp_proj(d1) @ D1 @ H
    R2 = perp_proj(d2.conj().T) @ D2.conj().T @ H
    M = R1.conj().T @ R1 + R2.conj().T @ R2
    return np.linalg.eigvalsh(M)[0]


for name, cx, expect_resonant in (("torus", torus_cw, False), ("Heisenberg", heis_cw, True)):
    for trial in range(3):
        xi = rng.normal(size=2)
        xi /= np.linalg.norm(xi)
        mu = first_order_mu(cx, xi)
        t = 1e-3
        lam = hodge_min(*cx(t * xi))
        ratio = lam / t**2
        if expect_resonant:
            ok = abs(mu) < 1e-8 and ratio < 1e-2  # lambda ~ (2 pi)^4 t^4 / (1 + ...)
            lam2 = hodge_min(*cx(2 * t * xi))
            slope = math.log(lam2 / lam) / math.log(2)
            check(f"C3 {name}: mu_1=0 and lambda_min ~ t^4, xi #{trial}", ok and abs(slope - 4) < 0.05,
                  f"mu={mu:.2e}, slope={slope:.3f}")
        else:
            ok = abs(ratio - mu) < 1e-2 * mu and abs(mu - (2 * math.pi) ** 2) < 1e-4
            check(f"C3 {name}: lambda_min/t^2 -> mu_1 = (2pi)^2, xi #{trial}", ok,
                  f"mu={mu:.6f}, ratio={ratio:.6f}")


# ---------------------------------------------------------------- C4: box covariance
def union_intervals(p, beta, r):
    """{v in [0,1): ||p v - beta|| < r} as a list of disjoint Fraction intervals."""
    out = []
    for m in range(p):
        a, b = (beta - r + m) / p, (beta + r + m) / p
        for shift in (-1, 0, 1):
            lo, hi = max(a + shift, Fraction(0)), min(b + shift, Fraction(1))
            if lo < hi:
                out.append((lo, hi))
    return out


def inter_measure(A, B):
    return sum(max(Fraction(0), min(b1, b2) - max(a1, a2)) for a1, b1 in A for a2, b2 in B)


random.seed(20261201)
primes = [p for p in range(3, 60) if all(p % q for q in range(2, int(p**0.5) + 1))]
worst = {1: 0.0, 2: 0.0, 3: 0.0}
for trial in range(150):
    p, l = random.sample(primes, 2)
    c = random.choice([1, 2, 3])
    rp = Fraction(random.randint(1, 40), 100)
    rl = Fraction(random.randint(1, 40), 100)
    joint, prod = Fraction(1), Fraction(1)
    for _ in range(c):
        bp = Fraction(random.randint(0, 999), 1000)
        bl = Fraction(random.randint(0, 999), 1000)
        Ap, Al = union_intervals(p, bp, rp), union_intervals(l, bl, rl)
        assert inter_measure(Ap, Ap) == 2 * rp and inter_measure(Al, Al) == 2 * rl
        joint *= inter_measure(Ap, Al)
        prod *= (2 * rp) * (2 * rl)
    cov = abs(joint - prod)
    bound = Fraction(2**c - 1, 3 * p * l)
    worst[c] = max(worst[c], float(cov / bound))
check("C4 |cov| <= (2^c-1)/(3 p l) for c=1,2,3 (exact)", max(worst.values()) <= 1,
      "max cov/bound by c: " + ", ".join(f"c={k}:{v:.3f}" for k, v in worst.items()))

# ---------------------------------------------------------------- C5: curved example
y1, y2 = sp.symbols("y1 y2", real=True)
Ft = 2 * sp.cos(2 * sp.pi * y1) + 2 * sp.cos(2 * sp.pi * y2) - 1
crit_vals = sorted({sp.nsimplify(Ft.subs({y1: a, y2: b})) for a in (0, sp.Rational(1, 2))
                    for b in (0, sp.Rational(1, 2))})
check("C5 critical values are -5, -1, 3 (zero regular)", crit_vals == [-5, -1, 3], str(crit_vals))
pt = {y1: sp.Rational(1, 3), y2: 0}
check("C5 F(1/3, 0) = 0", sp.simplify(Ft.subs(pt)) == 0)
F1, F2 = sp.diff(Ft, y1), sp.diff(Ft, y2)
slope = sp.simplify((-F2 / F1).subs(pt))
F11, F12, F22 = sp.diff(Ft, y1, 2), sp.diff(Ft, y1, y2), sp.diff(Ft, y2, 2)
# implicit second derivative y1''(y2) = -(F22 + 2 F12 y1' + F11 y1'^2) / F1
second = sp.simplify((-(F22 + 2 * F12 * slope + F11 * slope**2) / F1).subs(pt))
check("C5 graph y1(y2): slope 0, curvature != 0", slope == 0 and second != 0,
      f"y1'={slope}, y1''={second} = {float(second):.4f}")

print()
print("ALL PASS" if not FAIL else f"{len(FAIL)} FAILURES: {FAIL}")
