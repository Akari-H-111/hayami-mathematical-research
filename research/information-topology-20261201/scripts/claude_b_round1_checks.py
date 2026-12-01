"""Round 1 numerical checks for memo round1_claude-opus-b.md (Opus B).

Run with: python3 -B claude_b_round1_checks.py   (never use -O)

Conventions. A graph has vertices 0..n-1 and oriented edges (s, t, alpha)
with an integer voltage alpha in Z^d.  For y in R^d the twisted coboundary is
    (d_y f)(e) = exp(2 pi i <alpha(e), y>) f(t) - f(s).
The twisted vertex Laplacian is Lap_y = d_y^H d_y.  The minimum Euclidean
filling cost of a real 0-chain z (chain boundary = bilinear transpose of d_y)
is Fill_y(z) = sqrt(z^T Lap_y^{-1} z) when Lap_y is invertible.
"""
import itertools
import math
import sys

import numpy as np

RNG = np.random.default_rng(20261201)
TOL = 1e-8
RESULTS = []


def check(name, ok, detail=""):
    RESULTS.append((name, bool(ok)))
    print(("PASS " if ok else "FAIL ") + name + (("  " + detail) if detail else ""))


def cobound(n, edges, y):
    D = np.zeros((len(edges), n), dtype=complex)
    for k, (s, t, a) in enumerate(edges):
        D[k, t] += np.exp(2j * np.pi * np.dot(a, y))
        D[k, s] -= 1.0
    return D


def lap(n, edges, y):
    D = cobound(n, edges, y)
    return D.conj().T @ D


def fill2(n, edges, y, z):
    L = lap(n, edges, y)
    z = np.asarray(z, dtype=complex)
    return float(np.real(z.conj() @ np.linalg.solve(L, z)))


def fill2_direct(n, edges, y, z):
    """Minimum-norm solution of (d_y)^T c = z, computed by least squares."""
    A = cobound(n, edges, y).T
    c, *_ = np.linalg.lstsq(A, np.asarray(z, dtype=complex), rcond=None)
    assert np.allclose(A @ c, z, atol=1e-9)
    return float(np.vdot(c, c).real)


def rel_quotient(n, edges, y, A_set):
    """Return (D, P): coboundary and orthogonal projector onto B_rel^perp."""
    D = cobound(n, edges, y)
    rel_cols = [v for v in range(n) if v not in A_set]
    B = D[:, rel_cols]
    if B.shape[1] == 0:
        return D, np.eye(len(edges))
    U, s, _ = np.linalg.svd(B, full_matrices=True)
    r = int(np.sum(s > 1e-10))
    Ub = U[:, :r]
    return D, np.eye(len(edges)) - Ub @ Ub.conj().T


def quotient_rank(vectors, P):
    if not vectors:
        return 0
    M = P @ np.column_stack(vectors)
    return int(np.linalg.matrix_rank(M, tol=1e-9))


def random_graph(n, m, d):
    edges = []
    for v in range(1, n):  # spanning path keeps the graph connected
        edges.append((v - 1, v, RNG.integers(-2, 3, size=d)))
    while len(edges) < m:
        s, t = RNG.integers(0, n, size=2)
        edges.append((int(s), int(t), RNG.integers(-2, 3, size=d)))
    return edges


def wedge(d):
    return 1, [(0, 0, np.eye(d, dtype=int)[j]) for j in range(d)]


def cycle_edges(n, d=1, offset=0, voltage=None):
    voltage = np.eye(d, dtype=int)[0] if voltage is None else voltage
    es = []
    for k in range(n):
        a = voltage if k == n - 1 else np.zeros(d, dtype=int)
        es.append((offset + k, offset + (k + 1) % n, a))
    return es


# C1. dim H^1(G,{a};L_y) = b_1(G) for every y, including y = 0.
ok = True
for _ in range(20):
    n, m, d = int(RNG.integers(2, 6)), int(RNG.integers(5, 9)), 2
    edges = random_graph(n, m, d)
    for y in [np.zeros(d), RNG.random(d)]:
        D, P = rel_quotient(n, edges, y, {0})
        dimH1 = int(np.linalg.matrix_rank(P, tol=1e-9))
        ok &= dimH1 == m - n + 1
check("C1 dim H^1(G,{a};L_y) = b_1 for all y", ok)

# C2. A based automorphism preserving L_y fixes the seed: response = seed line.
# Wedge of two triangles at vertex 0; swap them; y = (s, s) is swap-invariant.
d = 2
edges = cycle_edges(3, d, 0, np.array([1, 0]))
edges = [(0, 1, edges[0][2]), (1, 2, edges[1][2]), (2, 0, edges[2][2])]
edges += [(0, 3, np.zeros(2, int)), (3, 4, np.zeros(2, int)), (4, 0, np.array([0, 1]))]
n = 5
perm_v = {0: 0, 1: 3, 2: 4, 3: 1, 4: 2}
perm_e = {0: 3, 1: 4, 2: 5, 3: 0, 4: 1, 5: 2}
y = np.array([0.137, 0.137])
D, P = rel_quotient(n, edges, y, {0})
Sigma = np.zeros((6, 6))
for e, f in perm_e.items():
    Sigma[f, e] = 1.0
seed = D @ np.eye(n)[0]
Pv = np.zeros((n, n))
for v, w in perm_v.items():
    Pv[w, v] = 1.0
# Sigma is a cochain map (Sigma D = D Pv), so it preserves B_rel; it fixes the seed.
chain_map = np.allclose(Sigma @ D, D @ Pv, atol=1e-12)
keeps_B = np.allclose(P @ Sigma @ D[:, 1:], 0, atol=1e-10)
fixed = chain_map and keeps_B and np.allclose(P @ (Sigma @ seed - seed), 0, atol=1e-10)
grows = quotient_rank([seed, Sigma @ seed], P)
check("C2 based symmetry fixes the seed; response dimension 1", fixed and grows == 1,
      f"rank={grows}")

# C3. Laplacian marks.  (i) The full 1-form Laplacian M = D D^H does NOT
# preserve B_rel, so it is not an admissible mark.  (ii) Its compression
# P M P to B_rel^perp has image in the seed line.  (iii) The relative
# Laplacian D_rel D_rel^H preserves B_rel and descends to zero.
ok_notadm, ok_comp, ok_rel = True, True, True
for _ in range(10):
    n, m, d = 4, 7, 2
    edges = random_graph(n, m, d)
    y = RNG.random(d)
    D, P = rel_quotient(n, edges, y, {0})
    seed = P @ D[:, 0]
    M = D @ D.conj().T
    ok_notadm &= not np.allclose(P @ M @ D[:, 1:], 0, atol=1e-9)
    C = P @ M @ P
    ok_comp &= int(np.linalg.matrix_rank(np.column_stack([C, seed]), tol=1e-9)) == 1
    Drel = D[:, 1:]
    Mrel = Drel @ Drel.conj().T
    ok_rel &= np.allclose(P @ Mrel @ Drel, 0, atol=1e-9) and np.allclose(P @ Mrel, 0, atol=1e-9)
check("C3a full Laplacian does not preserve B_rel (not an admissible mark)", ok_notadm)
check("C3b compression P M P has image in the seed line", ok_comp)
check("C3c relative Laplacian preserves B_rel and descends to zero", ok_rel)

# C4. Duality: Fill_y(e_a) * ||delta_y(1)||_quotient = 1, and Green formula.
ok_dual, ok_green = True, True
for _ in range(30):
    n, m, d = int(RNG.integers(2, 7)), int(RNG.integers(6, 11)), 2
    edges = random_graph(n, m, d)
    y = RNG.random(d)
    D, P = rel_quotient(n, edges, y, {0})
    qn = np.linalg.norm(P @ D[:, 0])
    f2 = fill2(n, edges, y, np.eye(n)[0])
    ok_dual &= abs(qn * math.sqrt(f2) - 1) < 1e-8
    z = RNG.standard_normal(n)
    ok_green &= abs(fill2(n, edges, y, z) - fill2_direct(n, edges, y, z)) < 1e-7 * (1 + f2)
check("C4a Green formula Fill^2 = <z, Lap^{-1} z> equals min-norm filler", ok_green)
check("C4b duality Fill_y(e_a) * ||delta_y(1)|| = 1", ok_dual)


# C5. Augmentation asymptotics: Fill_y(z)^2 (2 pi)^2 Q(y) -> |eps(z)|^2.
def Qform(n, edges, xi):
    """Q(xi) = min_f sum_e (f(t)-f(s)+<alpha,xi>)^2, and its minimizer f."""
    Dr = np.zeros((len(edges), n))
    b = np.zeros(len(edges))
    for k, (s, t, a) in enumerate(edges):
        Dr[k, t] += 1
        Dr[k, s] -= 1
        b[k] = np.dot(a, xi)
    f, *_ = np.linalg.lstsq(Dr, -b, rcond=None)
    r = Dr @ f + b
    return float(r @ r), f


def untwisted_green(n, edges, z):
    L = np.real(lap(n, edges, np.zeros(len(edges[0][2]))))
    return float(z @ np.linalg.pinv(L) @ z)


for nn in [3, 5, 8]:
    edges = cycle_edges(nn, 1)
    t = 1e-4
    xi = np.array([1.0])
    Q, _ = Qform(nn, edges, xi)
    val = fill2(nn, edges, t * xi, np.eye(nn)[0]) * (2 * np.pi) ** 2 * Q * t ** 2
    brief = val / nn ** 2  # the brief's constant would require val = 1/|V|^2
    check(f"C5 cycle C_{nn}: Fill^2 (2pi)^2 Q -> |eps|^2 = 1 (no |V|^-2 factor)",
          abs(val - 1) < 1e-3, f"value={val:.6f}; brief predicts {1/nn**2:.6f}")
# Two-vertex theta graph with three parallel edges, d = 2.
theta = [(0, 1, np.array([0, 0])), (0, 1, np.array([1, 0])), (0, 1, np.array([0, 1]))]
xi = np.array([0.6, -0.8])
Q, _ = Qform(2, theta, xi)
t = 1e-4
val = fill2(2, theta, t * xi, np.array([1.0, 0.0])) * (2 * np.pi) ** 2 * Q * t ** 2
check("C5 theta graph (|V|=2): Fill^2 (2pi)^2 Q -> 1", abs(val - 1) < 1e-3, f"value={val:.6f}")

# C6. Dipole limit is NOT the effective resistance in general and depends on
# the direction of approach when d >= 2.  Wedge of C_3 and C_4 at vertex 0.
edges = cycle_edges(3, 2, 0, np.array([1, 0]))
c4 = [(0, 3, np.zeros(2, int)), (3, 4, np.zeros(2, int)), (4, 5, np.zeros(2, int)),
      (5, 0, np.array([0, 1]))]
edges = edges + c4
n = 6
z = np.zeros(n)
z[1], z[4] = 1.0, -1.0
Reff = untwisted_green(n, edges, z)
lims = []
for ang in [0.0, 0.7, 1.3]:
    xi = np.array([math.cos(ang), math.sin(ang)])
    t = 1e-5
    lim_num = fill2(n, edges, t * xi, z)
    Q, f = Qform(n, edges, xi)
    lim_pred = Reff + (f @ z) ** 2 / Q
    lims.append((lim_num, lim_pred))
ok = all(abs(a - b) < 1e-4 for a, b in lims)
spread = max(a for a, _ in lims) - min(a for a, _ in lims)
check("C6 dipole limit = R_eff + <f_xi,z>^2/Q(xi), direction dependent",
      ok and spread > 0.05 and min(a for a, _ in lims) > Reff + 1e-3,
      "limits=" + ", ".join(f"{a:.5f}" for a, _ in lims) + f"; R_eff={Reff:.5f}")

# C7. The exact profile is not Aut(Z^d, Q)-invariant.  Triangle at 0, plus a
# second triangle joined to 0 by a bridge.  Q = (xi1^2 + xi2^2)/3 is
# swap-symmetric, but no graph symmetry swaps the triangles.
edges = [(0, 1, np.zeros(2, int)), (1, 2, np.zeros(2, int)), (2, 0, np.array([1, 0])),
         (0, 3, np.zeros(2, int)),
         (3, 4, np.zeros(2, int)), (4, 5, np.zeros(2, int)), (5, 3, np.array([0, 1]))]
n = 6
Qs = [Qform(n, edges, np.array(v))[0] for v in ([1, 0], [0, 1], [1, 1], [1, -1])]
q_sym = abs(Qs[0] - Qs[1]) < 1e-12 and abs(Qs[2] - Qs[3]) < 1e-12
y1, y2 = np.array([0.21, 0.05]), np.array([0.05, 0.21])
F1 = fill2(n, edges, y1, np.eye(n)[0])
F2 = fill2(n, edges, y2, np.eye(n)[0])
check("C7 Q swap-invariant but Fill_y(e_a) not swap-invariant",
      q_sym and abs(F1 - F2) > 1e-3, f"Fill^2 at (a,b): {F1:.6f}, at (b,a): {F2:.6f}")


# C8. Kenyon/Forman CRSF formula: det Lap_y = sum over cycle-rooted spanning
# forests of prod |hol - 1|^2; (Lap^{-1})_{aa} = Z_a / Z.
def crsf_sums(n, edges, y, a=0):
    Z, Za = 0.0, 0.0
    m = len(edges)
    for mask in range(1 << m):
        sub = [edges[k] for k in range(m) if mask >> k & 1]
        # components
        parent = list(range(n))

        def find(u):
            while parent[u] != u:
                parent[u] = parent[parent[u]]
                u = parent[u]
            return u
        for s, t, _ in sub:
            parent[find(s)] = find(t)
        comps = {}
        for v in range(n):
            comps.setdefault(find(v), []).append(v)
        ecount = {r: 0 for r in comps}
        for s, t, _ in sub:
            ecount[find(s)] += 1
        weight, valid_all, valid_a = 1.0, True, True
        for r, vs in comps.items():
            ne = ecount[r]
            has_a = a in vs
            if ne == len(vs):
                w = cycle_weight([e for e in sub if find(e[0]) == r], y)
                weight *= w
                if has_a:
                    valid_a = False
            elif ne == len(vs) - 1 and has_a:
                valid_all = False
            else:
                valid_all = valid_a = False
                break
        if valid_all:
            Z += weight
        if valid_a:
            Za += weight
    return Z, Za


def cycle_weight(comp_edges, y):
    es = list(comp_edges)
    while True:  # prune leaves
        deg = {}
        for s, t, _ in es:
            deg[s] = deg.get(s, 0) + 1
            deg[t] = deg.get(t, 0) + 1
        leaves = {v for v, k in deg.items() if k == 1}
        new = [e for e in es if e[0] not in leaves and e[1] not in leaves]
        if len(new) == len(es):
            break
        es = new
    # walk the cycle
    cur = es[0][0]
    used, hol = set(), 1.0 + 0j
    for _ in range(len(es)):
        for k, (s, t, a) in enumerate(es):
            if k in used:
                continue
            ph = np.exp(2j * np.pi * np.dot(a, y))
            if s == cur:
                used.add(k)
                hol *= ph
                cur = t
                break
            if t == cur:
                used.add(k)
                hol /= ph
                cur = s
                break
    return abs(hol - 1) ** 2


ok = True
for _ in range(6):
    n, m, d = 4, 7, 2
    edges = random_graph(n, m, d)
    y = RNG.random(d)
    Z, Za = crsf_sums(n, edges, y)
    L = lap(n, edges, y)
    ok &= abs(Z - np.linalg.det(L).real) < 1e-7 * max(1, Z)
    ok &= abs(Za / Z - fill2(n, edges, y, np.eye(n)[0])) < 1e-7
check("C8 Fill_y(e_a)^2 = Z_a(y)/Z(y) (cycle-rooted spanning forests)", ok)

# C9. Finite abelian cover: deck-group response and its Gram/Fourier identity.
def cover(n, edges, N, d):
    idx = {}
    for v in range(n):
        for g in itertools.product(range(N), repeat=d):
            idx[(v, g)] = len(idx)
    cedges = []
    for s, t, a in edges:
        for g in itertools.product(range(N), repeat=d):
            h = tuple((np.array(g) + a) % N)
            cedges.append((idx[(s, g)], idx[(t, h)], np.zeros(d, int)))
    return len(idx), cedges, idx


ok_dim, ok_four, ok_cond = True, True, True
for trial in range(3):
    n, m, d, N = 3, 5, 2, 3
    edges = random_graph(n, m, d)
    # make sure theta is onto Z^2: add loops at vertex 0 with voltages e1, e2
    edges += [(0, 0, np.array([1, 0])), (0, 0, np.array([0, 1]))]
    Nc, cedges, idx = cover(n, edges, N, d)
    group = list(itertools.product(range(N), repeat=d))
    A = {idx[(0, g)] for g in group}
    D, P = rel_quotient(Nc, cedges, np.zeros(d), A)
    seeds = [D[:, idx[(0, g)]] for g in group]
    dimN = quotient_rank(seeds, P)
    ok_dim &= dimN == N ** d - 1
    s0 = P @ seeds[0]
    gram = {g: np.vdot(P @ seeds[group.index(g)], s0) for g in group}
    for w in group:
        omega = np.array(w) / N
        ghat = sum(gram[g] * np.exp(-2j * np.pi * np.dot(omega, g)) for g in group)
        target = 0.0 if not any(w) else 1.0 / fill2(n, edges, omega, np.eye(n)[0])
        ok_four &= abs(ghat - target) < 1e-8
    mean_inv = np.mean([0.0 if not any(w) else 1.0 / fill2(n, edges, np.array(w) / N,
                                                          np.eye(n)[0]) for w in group])
    ok_cond &= abs(np.vdot(s0, s0).real - mean_inv) < 1e-9
check("C9a deck response on (Z/3)^2 cover has dimension N^d - 1 = 8", ok_dim)
check("C9b Fourier transform of deck Gram function = Fill_omega(e_a)^{-2}", ok_four)
check("C9c ||delta(e_a-hat)||^2 = mean over N-torsion omega of Fill_omega^{-2}", ok_cond)

# C9d. Cyclic cover attached to a torsion character x of order N: the Fourier
# transform of the deck Gram function is the q-profile Fill_{q,x}(e_a)^{-2}.
ok = True
for (nG, eG, x_t, Nn) in [(1, wedge(2)[1], np.array([1, 2]) / 5, 5),
                         (2, theta, np.array([1, 3]) / 7, 7)]:
    e1 = [(s_, t_, np.array([int(round(Nn * np.dot(x_t, a_))) % Nn])) for s_, t_, a_ in eG]
    Nc, cedges, idx = cover(nG, e1, Nn, 1)
    group = list(itertools.product(range(Nn), repeat=1))
    A = {idx[(0, g)] for g in group}
    D, P = rel_quotient(Nc, cedges, np.zeros(1), A)
    s0 = P @ D[:, idx[(0, (0,))]]
    gram = {g: np.vdot(P @ D[:, idx[(0, g)]], s0) for g in group}
    for k in range(Nn):
        ghat = sum(gram[(g,)] * np.exp(-2j * np.pi * k * g / Nn) for (g,) in group)
        target = 0.0 if k == 0 else 1.0 / fill2(nG, eG, k * x_t, np.eye(nG)[0])
        ok &= abs(ghat - target) < 1e-8
check("C9d cyclic cover of order N: Fourier(deck Gram)(k) = Fill_{k,x}(e_a)^{-2}", ok)

# C10. Chebyshev-Newton: b_1..b_d recover x up to B_d; b_q is B_d-invariant.
from numpy.polynomial import chebyshev as Ch
from numpy.polynomial import polynomial as Po
ok = True
for d in [2, 3, 4]:
    for _ in range(5):
        x = RNG.random(d)
        b2 = [np.sum(np.abs(np.exp(2j * np.pi * q * x) - 1) ** 2) for q in range(1, d + 1)]
        S = [(2 * d - v) / 2 for v in b2]  # S_q = sum_j T_q(c_j)
        # convert T_q to monomials and solve the triangular system for power sums
        p = [float(d)]
        for q in range(1, d + 1):
            coef = Ch.cheb2poly([0] * q + [1])
            rest = sum(coef[k] * p[k] for k in range(q))
            p.append((S[q - 1] - rest) / coef[q])
        e = [1.0]  # Newton's identities
        for k in range(1, d + 1):
            e.append(sum((-1) ** (i - 1) * e[k - i] * p[i] for i in range(1, k + 1)) / k)
        poly = [(-1) ** k * e[k] for k in range(d + 1)]  # coefficients high->low
        roots = np.sort(np.real(np.roots(poly)))
        ok &= np.allclose(roots, np.sort(np.cos(2 * np.pi * x)), atol=1e-6)
        sx = np.where(RNG.random(d) < 0.5, -x, x)[RNG.permutation(d)]
        ok &= all(abs(np.sum(np.abs(np.exp(2j * np.pi * q * sx) - 1) ** 2) -
                      np.sum(np.abs(np.exp(2j * np.pi * q * x) - 1) ** 2)) < 1e-9
                  for q in range(1, 40))
# d scales are needed: for d = 2, b_1 alone does not separate cos-multisets.
xa = np.array([0.1, 0.3])
c_sum = np.sum(np.cos(2 * np.pi * xa))
xb0 = 0.05
xb1 = math.acos(c_sum - math.cos(2 * np.pi * xb0)) / (2 * np.pi)
xb = np.array([xb0, xb1])
same_b1 = abs(np.sum(np.abs(np.exp(2j * np.pi * xa) - 1) ** 2) -
              np.sum(np.abs(np.exp(2j * np.pi * xb) - 1) ** 2)) < 1e-12
diff_b2 = abs(np.sum(np.abs(np.exp(4j * np.pi * xa) - 1) ** 2) -
              np.sum(np.abs(np.exp(4j * np.pi * xb) - 1) ** 2)) > 1e-3
check("C10 Chebyshev-Newton recovery up to B_d; b_1 alone insufficient for d=2",
      ok and same_b1 and diff_b2, f"recovery={ok}, same_b1={same_b1}, diff_b2={diff_b2}")

# C11. Mahler-measure average (graph Sudler sums).  Wedge R_2: the average of
# log Fill_{q,x}(1)^{-2} = log b_q(x)^2 over q tends to the spanning-tree
# entropy of Z^2, 4G/pi (G = Catalan's constant), for typical x.
catalan = 0.915965594177219015
Qmax = 2_000_000
x = np.array([math.sqrt(2) - 1, (math.sqrt(5) - 1) / 2])
qs = np.arange(1, Qmax + 1)
vals = np.zeros(Qmax)
for j in range(2):
    ph = np.mod(qs * x[j], 1.0)
    vals += 2 - 2 * np.cos(2 * np.pi * ph)
avg = np.mean(np.log(vals))
check("C11a wedge R_2: mean_q log b_q(x)^2 -> 4G/pi (NUM, Q = 2e6)",
      abs(avg - 4 * catalan / np.pi) < 5e-3, f"avg={avg:.5f}, 4G/pi={4*catalan/np.pi:.5f}")

# Multi-vertex example: theta graph.  Average of log Fill^{-2} along q versus
# m(det Lap) - m(det Lap^(a)) computed on an offset grid.
n, edges = 2, theta
Mg = 400
grid = (np.arange(Mg) + 0.5) / Mg
acc = 0.0
for u in grid:
    for v in grid:
        L = lap(n, edges, np.array([u, v]))
        acc += math.log(np.linalg.det(L).real) - math.log(L[1, 1].real)
mahler = acc / Mg ** 2
Qm = 200_000
s = 0.0
for q in range(1, Qm + 1):
    L = lap(n, edges, q * x)
    s += math.log(np.linalg.det(L).real) - math.log(L[1, 1].real)
check("C11b theta graph: mean_q log Fill_{q,x}^{-2} ~ m(det Lap) - m(Lap_aa-minor) (NUM)",
      abs(s / Qm - mahler) < 2e-2, f"avg={s/Qm:.5f}, Mahler difference={mahler:.5f}")

npass = sum(ok for _, ok in RESULTS)
print(f"\n{npass}/{len(RESULTS)} checks passed")
sys.exit(0 if npass == len(RESULTS) else 1)
