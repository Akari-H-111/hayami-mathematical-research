#!/usr/bin/env python3
"""Verifier for Section 5 of Information Topology Paper III (gauge and Hoelder no-go).

Exact (SymPy) checks:
  E1  D1 D2 = 0 for the one-face torus, the Heisenberg complex and the n x n grid on T^2 (n = 2, 3).
  E2  D(-y) is the entrywise conjugate of D(y) for these complexes (integer Laurent entries).
  E3  n x n grid, n >= 2: every edge row of D2 has exactly two nonzero entries, each +-(monomial),
      in two different faces (loopless dual graph); for n = 1 the row entries are binomials.
  E4  n x n grid: the voltages of a cycle basis of the bipartite support graph generate Z^2.
  E5  Heisenberg: the support graph of D2 is a tree (5 edges, 6 vertices, connected).
  E6  Heisenberg: det(t - D2^* D2) = t (t^2 - (1 + 2 s^2) t + s^4) with s^2 = |1-u|^2 + |1-v|^2.
Numeric checks (fixed seed, double precision):
  N1  Weyl: max_j |s_j(A) - s_j(B)| <= ||A - B|| for random rectangular complex A, B, with
      equality for the aligned singular value decompositions.
  N2  One-face torus: the closed form of the diagonal-gauge distance equals a brute-force
      minimum over phases, and it vanishes on the Klein-four orbit.
  N3  Koszul torus K_d (d = 2, 3): the positive singular values of D_{k+1}(y) all equal b_1(y).
  N4  Heisenberg: singular values (sqrt(l+), sqrt(l-), 0); s^2/sqrt(17) <= sqrt(l-) <= s^2.
  N5  2 x 2 grid: a gauge-invariant cycle holonomy separates y from -y.
Prints a JSON summary; exits non-zero on the first failure.
"""
import itertools
import json
import sys

import numpy as np
import sympy as sp

CHECKS = {}


def check(group, ok, message):
    if not ok:
        print(f"FAIL [{group}] {message}")
        sys.exit(1)
    CHECKS[group] = CHECKS.get(group, 0) + 1


u, v = sp.symbols("u v")
y1, y2 = sp.symbols("y1 y2", real=True)


# ----------------------------------------------------------------- complexes
def torus_one_face():
    D1 = sp.Matrix([[u - 1, v - 1]])
    D2 = sp.Matrix([[1 - v], [u - 1]])
    return D1, D2


def heisenberg():
    D1 = sp.Matrix([[u - 1, v - 1, 0]])
    D2 = sp.Matrix([[1 - v, 0, 0], [u - 1, 0, 0], [-1, u - 1, v - 1]])
    return D1, D2


def grid(n):
    """n x n square grid on T^2. Vertex (i,j); edges h(i,j): (i,j)->(i+1,j), v(i,j): (i,j)->(i,j+1);
    face f(i,j) with boundary h(i,j) + v(i+1,j) - h(i,j+1) - v(i,j). Wrapping across i = n-1
    multiplies by u, across j = n-1 by v."""
    V = [(i, j) for i in range(n) for j in range(n)]
    E = [("h", i, j) for i in range(n) for j in range(n)] + [("v", i, j) for i in range(n) for j in range(n)]
    F = [(i, j) for i in range(n) for j in range(n)]
    vi = {x: k for k, x in enumerate(V)}
    ei = {x: k for k, x in enumerate(E)}
    D1 = sp.zeros(len(V), len(E))
    for (kind, i, j), col in ei.items():
        if kind == "h":
            D1[vi[((i + 1) % n, j)], col] += u if i == n - 1 else 1
        else:
            D1[vi[(i, (j + 1) % n)], col] += v if j == n - 1 else 1
        D1[vi[(i, j)], col] -= 1
    D2 = sp.zeros(len(E), len(F))
    for col, (i, j) in enumerate(F):
        D2[ei[("h", i, j)], col] += 1
        D2[ei[("v", (i + 1) % n, j)], col] += u if i == n - 1 else 1
        D2[ei[("h", i, (j + 1) % n)], col] -= v if j == n - 1 else 1
        D2[ei[("v", i, j)], col] -= 1
    return D1, D2


def monomial_exponent(entry):
    """Return (sign, (a, b)) if entry = +-u^a v^b with a, b >= 0, else None."""
    entry = sp.expand(entry)
    if entry == 0:
        return None
    sign = 1
    if entry.could_extract_minus_sign():
        sign, entry = -1, -entry
    poly = sp.Poly(entry, u, v)
    if len(poly.terms()) != 1 or poly.terms()[0][1] != 1:
        return None
    return sign, poly.terms()[0][0]


def is_zero_matrix(M):
    return all(sp.expand(x) == 0 for x in M)


# ----------------------------------------------------------------- exact checks
complexes = {"torus_one_face": torus_one_face(), "heisenberg": heisenberg(),
             "grid2": grid(2), "grid3": grid(3)}
for name, (D1, D2) in complexes.items():
    check("E1 D1*D2=0", is_zero_matrix(D1 * D2), name)
    sub = {u: sp.exp(2 * sp.pi * sp.I * y1), v: sp.exp(2 * sp.pi * sp.I * y2)}
    sub_neg = {u: sp.exp(-2 * sp.pi * sp.I * y1), v: sp.exp(-2 * sp.pi * sp.I * y2)}
    Dy, Dneg = D2.subs(sub), D2.subs(sub_neg)
    check("E2 D(-y)=conj D(y)", is_zero_matrix(Dneg - Dy.conjugate()), name)

for n in (1, 2, 3):
    _, D2 = grid(n)
    rows_ok = True
    for r in range(D2.rows):
        nz = [c for c in range(D2.cols) if sp.expand(D2[r, c]) != 0]
        mono = [monomial_exponent(D2[r, c]) for c in nz]
        rows_ok &= len(nz) == 2 and all(m is not None for m in mono)
    check("E3 loopless dual <=> two monomial entries per edge", rows_ok == (n >= 2), f"n={n}")


def support_cycle_voltages(D2):
    """Bipartite support graph: rows (edges of X) and columns (faces). Each nonzero entry
    +-u^a v^b is a graph edge with voltage (a, b), oriented row -> column. Returns the
    voltages of the fundamental cycles of a BFS spanning forest, and (#V, #E, #components)."""
    nodes = [("r", r) for r in range(D2.rows)] + [("c", c) for c in range(D2.cols)]
    adj = {x: [] for x in nodes}
    edges = []
    for r in range(D2.rows):
        for c in range(D2.cols):
            m = monomial_exponent(D2[r, c])
            if sp.expand(D2[r, c]) != 0:
                g = np.array(m[1] if m else (0, 0))
                edges.append((("r", r), ("c", c), g))
                adj[("r", r)].append((("c", c), g))
                adj[("c", c)].append((("r", r), -g))
    pot, comps = {}, 0
    for s in nodes:
        if s in pot or not adj[s]:
            continue
        comps += 1
        pot[s] = np.zeros(2, dtype=int)
        queue = [s]
        while queue:
            x = queue.pop()
            for w, g in adj[x]:
                if w not in pot:
                    pot[w] = pot[x] + g
                    queue.append(w)
    cycles = [pot[a] + g - pot[b] for a, b, g in edges]
    cycles = [c for c in cycles if c.any()]
    touched = {x for x in nodes if adj[x]}
    return cycles, (len(touched), len(edges), comps)


for n in (2, 3):
    _, D2 = grid(n)
    cyc, (nv, ne, nc) = support_cycle_voltages(D2)
    M = sp.Matrix(cyc).T if cyc else sp.zeros(2, 1)
    from sympy.matrices.normalforms import smith_normal_form
    snf = smith_normal_form(M, domain=sp.ZZ)
    diag = [abs(snf[i, i]) for i in range(min(snf.shape))]
    check("E4 cycle voltages generate Z^2", nc == 1 and diag[:2] == [1, 1], f"n={n} snf={diag}")

_, H2 = heisenberg()
support = [(r, c) for r in range(3) for c in range(3) if sp.expand(H2[r, c]) != 0]
_, (nv, ne, nc) = support_cycle_voltages(H2.applyfunc(lambda x: 1 if sp.expand(x) != 0 else 0))
check("E5 Heisenberg support is a tree", (nv, ne, nc) == (6, 5, 1) and len(support) == 5,
      f"{(nv, ne, nc)}")

t = sp.symbols("t")
p, q = sp.symbols("p q")  # p = u - 1, q = v - 1 as independent complex symbols
P = sp.Matrix([[-q, 0, 0], [p, 0, 0], [-1, p, q]])
G = P.H * P
s2 = p * sp.conjugate(p) + q * sp.conjugate(q)
charpoly = sp.expand((t * sp.eye(3) - G).det())
check("E6 Heisenberg characteristic polynomial",
      sp.expand(charpoly - t * (t**2 - (1 + 2 * s2) * t + s2**2)) == 0, "det(t - D2^* D2)")

# ----------------------------------------------------------------- numeric checks
rng = np.random.default_rng(20261201)
for trial in range(200):
    m, n = rng.integers(1, 6, size=2)
    A = rng.normal(size=(m, n)) + 1j * rng.normal(size=(m, n))
    B = rng.normal(size=(m, n)) + 1j * rng.normal(size=(m, n))
    sa, sb = np.linalg.svd(A, compute_uv=False), np.linalg.svd(B, compute_uv=False)
    gap = np.max(np.abs(sa - sb))
    check("N1 Weyl inequality", gap <= np.linalg.norm(A - B, 2) + 1e-10, f"trial {trial}")
    Pa, Sa, Qha = np.linalg.svd(A)
    Pb, Sb, Qhb = np.linalg.svd(B)
    U = Pa @ Pb.conj().T              # U = P_A P_B^*
    Vstar = Qhb.conj().T @ Qha          # V = Q_A Q_B^*, so V^* = Q_B Q_A^*
    attained = np.linalg.norm(A - U @ B @ Vstar, 2)
    check("N1 aligned SVD attains the minimum", abs(attained - gap) < 1e-9, f"trial {trial}")


def one_face_closed(y, yp):
    s = lambda x: abs(np.sin(np.pi * x))
    return 2 * np.hypot(s(y[0]) - s(yp[0]), s(y[1]) - s(yp[1]))


def one_face_brute(y, yp, steps=720):
    w = np.array([1 - np.exp(2j * np.pi * y[1]), np.exp(2j * np.pi * y[0]) - 1])
    wp = np.array([1 - np.exp(2j * np.pi * yp[1]), np.exp(2j * np.pi * yp[0]) - 1])
    ph = np.exp(2j * np.pi * np.arange(steps) / steps)
    # V is a 1x1 phase; it can be absorbed into U, so minimise each coordinate separately.
    return np.sqrt(sum(np.min(np.abs(w[i] - ph * wp[i])) ** 2 for i in range(2)))


for trial in range(200):
    y, yp = rng.random(2), rng.random(2)
    closed, brute = one_face_closed(y, yp), one_face_brute(y, yp)
    check("N2 one-face closed form = brute force", closed <= brute + 1e-12 and brute - closed < 2e-2,
          f"{closed} vs {brute}")
    for signs in itertools.product((1, -1), repeat=2):
        check("N2 Klein-four orbit has distance 0", one_face_closed(y, np.array(signs) * y) < 1e-12,
              f"{y} {signs}")


def koszul_matrix(d, k, y):
    """Matrix of D_{k+1}(y): Lambda^{k+1} -> Lambda^k, e_I -> sum_p (-1)^p w_{j_p} e_{I - j_p}."""
    w = np.exp(2j * np.pi * np.asarray(y)) - 1
    src = list(itertools.combinations(range(d), k + 1))
    tgt = {I: r for r, I in enumerate(itertools.combinations(range(d), k))}
    M = np.zeros((len(tgt), len(src)), dtype=complex)
    for c, I in enumerate(src):
        for pos, j in enumerate(I):
            M[tgt[I[:pos] + I[pos + 1:]], c] += (-1) ** pos * w[j]
    return M


for d in (2, 3):
    for k in range(d):
        for trial in range(20):
            y = rng.random(d)
            sv = np.linalg.svd(koszul_matrix(d, k, y), compute_uv=False)
            b1 = np.linalg.norm(np.exp(2j * np.pi * y) - 1)
            pos = sv[sv > 1e-9]
            from math import comb
            check("N3 Koszul singular values = b_1", len(pos) == comb(d - 1, k)
                  and np.allclose(pos, b1, atol=1e-9), f"d={d} k={k}")

for trial in range(200):
    y = rng.random(2) * (0.5 if trial % 2 else 1e-2)
    uu, vv = np.exp(2j * np.pi * y)
    D = np.array([[1 - vv, 0, 0], [uu - 1, 0, 0], [-1, uu - 1, vv - 1]])
    sv = np.linalg.svd(D, compute_uv=False)
    S2 = abs(1 - uu) ** 2 + abs(1 - vv) ** 2
    lp = ((1 + 2 * S2) + np.sqrt(1 + 4 * S2)) / 2
    lm = ((1 + 2 * S2) - np.sqrt(1 + 4 * S2)) / 2
    check("N4 Heisenberg singular values", np.allclose(sv, [np.sqrt(lp), np.sqrt(lm), 0], atol=1e-9),
          f"{sv}")
    check("N4 s^2/sqrt(17) <= sigma_2 <= s^2",
          S2 / np.sqrt(17) - 1e-12 <= np.sqrt(lm) <= S2 + 1e-12, f"{S2}")

def gauge_fixed_invariants(D):
    """Diagonal-gauge invariants of a matrix D whose nonzero entries are unimodular: normalise the
    entries on a BFS spanning forest of the support graph to their constant signs; the remaining
    (non-tree) entries are then invariant under the diagonal gauge."""
    rows, cols = D.shape
    adj = {}
    for r in range(rows):
        for c in range(cols):
            if abs(D[r, c]) > 1e-12:
                adj.setdefault(("r", r), []).append(("c", c))
                adj.setdefault(("c", c), []).append(("r", r))
    phase, tree = {}, set()
    for s0 in adj:
        if s0 in phase:
            continue
        phase[s0] = 1.0 + 0j
        queue = [s0]
        while queue:
            x = queue.pop()
            for w in adj[x]:
                if w in phase:
                    continue
                r, c = (x[1], w[1]) if x[0] == "r" else (w[1], x[1])
                e = D[r, c] / abs(D[r, c])
                # want phi_r e conj(psi_c) = 1
                phase[w] = phase[x] * e if x[0] == "r" else phase[x] * np.conj(e)
                tree.add((r, c))
                queue.append(w)
    return {(r, c): phase[("r", r)] * D[r, c] * np.conj(phase[("c", c)])
            for r in range(rows) for c in range(cols)
            if abs(D[r, c]) > 1e-12 and (r, c) not in tree}


_, G2 = grid(2)
G2f = sp.lambdify((u, v), G2, "numpy")
for trial in range(100):
    y = rng.random(2)
    Dy = np.array(G2f(*np.exp(2j * np.pi * y)), dtype=complex)
    Dm = np.array(G2f(*np.exp(-2j * np.pi * y)), dtype=complex)
    iy, im_ = gauge_fixed_invariants(Dy), gauge_fixed_invariants(Dm)
    differ = max(abs(iy[key] - im_[key]) for key in iy)
    half = min(abs(np.sin(2 * np.pi * y[0])), abs(np.sin(2 * np.pi * y[1])))
    check("N5 gauge-invariant holonomy separates y from -y", differ > 1e-6 or half < 1e-6, f"{y}")

total = sum(CHECKS.values())
print(json.dumps({"status": "PASS", "total_checks": total, "checks": CHECKS,
                  "numpy": np.__version__, "sympy": sp.__version__}, indent=2))
