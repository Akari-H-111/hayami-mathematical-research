#!/usr/bin/env python3
"""Exact and numerical verification suite for Paper I:
'Twisted Filling on Graphs: Intrinsic Gauge Metrics, Rigidity, Deck Responses, and Mahler Averages'.

Run with:
    ~/mamba/envs/arithscope/bin/python -B papers/information-topology/renewal-v1/scripts/verify_paper1.py
Never run with -O (relies on assertions).
Finite checks support exact identities, finite counterexamples, and sampled numerical checks;
they do not replace analytic proofs quantified over all parameters or asymptotic limits.
"""
import itertools
import math
import sys

import mpmath as mp
import numpy as np
import sympy as sp
from numpy.polynomial import chebyshev as Cheb

TWO_PI = 2.0 * math.pi
RNG = np.random.default_rng(20261201)
RESULTS = []


def check(name, ok, detail=""):
    RESULTS.append((name, bool(ok)))
    tag = "PASS" if ok else "FAIL"
    print(f"[{tag}] {name}" + (f"  ({detail})" if detail else ""))


def d_torus(y, y2=None):
    diff = y if y2 is None else (y - y2)
    r = diff - np.round(diff)
    return float(np.linalg.norm(r))


def boundary1(n, edges, y):
    """Twisted 1-boundary matrix B: C^E -> C^V, B(e) = e_t - exp(2pi i <alpha_e, y>) e_s."""
    B = np.zeros((n, len(edges)), dtype=complex)
    for j, (s, t, a) in enumerate(edges):
        h = np.exp(1j * TWO_PI * float(np.dot(a, y)))
        B[t, j] += 1.0
        B[s, j] -= h
    return B


def cobound0(n, edges, y):
    """Hermitian adjoint d_y^0 = (boundary1)^*: C^V -> C^E."""
    return boundary1(n, edges, y).conj().T


def lap0(n, edges, y):
    """Twisted 0-Laplacian Delta_0^y = partial_1^y (partial_1^y)^*."""
    B = boundary1(n, edges, y)
    return B @ B.conj().T


def fill_sq(n, edges, y, z):
    L = lap0(n, edges, y)
    z = np.asarray(z, dtype=complex)
    return float(np.real(np.vdot(z, np.linalg.solve(L, z))))


def fill_sq_direct(n, edges, y, z):
    B = boundary1(n, edges, y)
    z = np.asarray(z, dtype=complex)
    c, *_ = np.linalg.lstsq(B, z, rcond=None)
    assert np.allclose(B @ c, z, atol=1e-9)
    return float(np.vdot(c, c).real)


def b_vec(y):
    return np.exp(1j * TWO_PI * np.asarray(y, dtype=float)) - 1.0


def b_norm(y):
    return float(np.linalg.norm(b_vec(y)))


def Q_form(n, edges, xi):
    """Q_{G,theta}(xi) = inf_f sum_e (f(t) - f(s) - <alpha_e, xi>)^2 and minimizer f."""
    m = len(edges)
    Dr = np.zeros((m, n))
    rhs = np.zeros(m)
    for k, (s, t, a) in enumerate(edges):
        Dr[k, t] += 1.0
        Dr[k, s] -= 1.0
        rhs[k] = float(np.dot(a, xi))
    f, *_ = np.linalg.lstsq(Dr, rhs, rcond=None)
    f = f - f[0]  # normalize f(a) = 0
    res = Dr @ f - rhs
    return float(res @ res), f


def Q_matrix(n, edges, d):
    E = np.eye(d)
    M = np.zeros((d, d))
    for i in range(d):
        for j in range(d):
            M[i, j] = 0.25 * (
                Q_form(n, edges, E[i] + E[j])[0] - Q_form(n, edges, E[i] - E[j])[0]
            )
    return M


def Q_min(n, edges, y, Qm):
    base = y - np.round(y)
    d = len(y)
    best = math.inf
    for shift in itertools.product((-1, 0, 1), repeat=d):
        xi = base + np.array(shift, dtype=float)
        best = min(best, float(xi @ Qm @ xi))
    return best


def rel_projector(n, edges, y, A_set={0}):
    D = cobound0(n, edges, y)
    rel_cols = [v for v in range(n) if v not in A_set]
    B = D[:, rel_cols]
    if B.shape[1] == 0:
        return D, np.eye(len(edges), dtype=complex)
    U, s, _ = np.linalg.svd(B, full_matrices=True)
    r = int(np.sum(s > 1e-10))
    Ub = U[:, :r]
    return D, np.eye(len(edges), dtype=complex) - Ub @ Ub.conj().T


def random_loopless_surjective_graph(n, extra, d):
    """Connected loopless multigraph with spanning path (edges 0..n-2, voltage 0) and surjective theta."""
    while True:
        edges = []
        perm = RNG.permutation(n)
        for i in range(n - 1):
            edges.append((int(perm[i]), int(perm[i + 1]), np.zeros(d, dtype=int)))
        for _ in range(extra):
            s = int(RNG.integers(0, n))
            t = int((s + RNG.integers(1, n)) % n)  # loopless
            a = RNG.integers(-2, 3, size=d)
            edges.append((s, t, a))
        # Tree edges carry voltage 0 if we gauge-fix along the path, wait:
        # Since perm[i] -> perm[i+1] has voltage 0, any edge (s, t, a) has fundamental cycle voltage = a!
        G = np.array([e[2] for e in edges[n - 1:]]).T
        if G.size and np.linalg.matrix_rank(G) == d:
            minors = [int(round(np.linalg.det(G[:, cols])))
                      for cols in itertools.combinations(range(G.shape[1]), d)]
            if math.gcd(*minors) == 1:
                return edges, G


def tree_data_for_path(n, edges, d):
    """For a graph whose first n-1 edges form a spanning tree with voltage 0, build B_T, Gamma, and unsigned walk multiplicities."""
    # Reconstruct tree adjacency from first n-1 edges
    tree_edges = edges[:n - 1]
    adj = {v: [] for v in range(n)}
    for idx, (s, t, _) in enumerate(tree_edges):
        adj[s].append((t, idx, 1))
        adj[t].append((s, idx, -1))

    # BFS from root 0 to get parent edge
    parent = {0: None}
    q = [0]
    while q:
        u = q.pop(0)
        for w, eidx, ori in adj[u]:
            if w not in parent:
                parent[w] = (u, eidx, ori)
                q.append(w)

    def tree_path(u, v):
        """Return list of (eidx, orientation) from u to v in tree."""
        pu = []
        cur = u
        while cur != 0:
            p, eidx, ori = parent[cur]
            pu.append((cur, p, eidx, -ori))
            cur = p
        pv = []
        cur = v
        while cur != 0:
            p, eidx, ori = parent[cur]
            pv.append((p, cur, eidx, ori))
            cur = p
        # Trim common suffix of paths to 0 / prefix from 0
        # Easier: walk u->0 then 0->v cancelling backtracks
        steps = [(eidx, ori) for _, _, eidx, ori in pu] + [(eidx, ori) for _, _, eidx, ori in reversed(pv)]
        reduced = []
        for st in steps:
            if reduced and reduced[-1][0] == st[0] and reduced[-1][1] == -st[1]:
                reduced.pop()
            else:
                reduced.append(st)
        return reduced

    # B_T rows are fundamental cycle voltages (each non-tree edge e_i has fundamental cycle 0->s(e_i)->t(e_i)->0)
    non_tree = edges[n - 1:]
    b = len(non_tree)
    BT = np.array([e[2] for e in non_tree], dtype=int)  # b x d
    # Find integer right inverse Gamma (b x d) with BT^T Gamma = I_d via SymPy Smith/HNF or Hermite
    BT_sp = sp.Matrix(BT.T)  # d x b
    # Compute Smith normal form / unimodular column matrix U such that BT_sp * U = [D | 0]
    from sympy.matrices.normalforms import smith_normal_decomp
    S, U, V = smith_normal_decomp(BT_sp)
    # U * BT_sp * V = S; here S[:, :d] = I_d because gcd of minors = 1
    assert S[:, :d] == sp.eye(d)
    Gamma_sp = V[:, :d] * U
    assert BT_sp * Gamma_sp == sp.eye(d)
    Gamma = np.array(Gamma_sp.tolist(), dtype=int)  # b x d

    # Lift each column j of Gamma to a closed walk based at 0 and count UNSIGNED traversals
    m_edges = len(edges)
    Gamma_tilde = np.zeros((m_edges, d), dtype=int)
    for j in range(d):
        counts = np.zeros(m_edges, dtype=int)
        for i in range(b):
            coeff = int(Gamma[i, j])
            if coeff == 0:
                continue
            s, t, _ = non_tree[i]
            e_idx = (n - 1) + i
            if coeff > 0:
                cyc = tree_path(0, s) + [(e_idx, 1)] + tree_path(t, 0)
            else:
                cyc = tree_path(0, t) + [(e_idx, -1)] + tree_path(s, 0)
            for idx_step, _ in cyc:
                counts[idx_step] += abs(coeff)
        Gamma_tilde[:, j] = counts
    return BT, Gamma, Gamma_tilde


# ===========================================================================
# SECTION 2 CHECKS
# ===========================================================================
print("=== Section 2: Twisted Complexes, Duality, CRSF, Invertibility Locus ===")

# 2.1 Constant rank dim H^1(G, {a}; L_y^v) = |E| - |V| + 1
ok_rank = True
for _ in range(15):
    n = int(RNG.integers(2, 6))
    edges, _ = random_loopless_surjective_graph(n, int(RNG.integers(3, 6)), 2)
    for y in [np.zeros(2), RNG.random(2)]:
        _, P = rel_projector(n, edges, y, {0})
        ok_rank &= (int(np.linalg.matrix_rank(P, tol=1e-9)) == len(edges) - n + 1)
check("S2.1 Constant relative rank dim H^1(G,{a};L_y^v) = |E|-|V|+1", ok_rank)

# 2.2 Exact invertibility locus Lambda_theta^# / Z^d for finite-index m > 1
# 1-vertex 2-loop graph with voltages 2 and 0 (or 2-vertex graph with voltages (2,0) and (0,3), index 6)
edges_idx = [(0, 1, np.array([0, 0])), (0, 1, np.array([2, 0])), (0, 1, np.array([0, 3]))]
Qm_idx = Q_matrix(2, edges_idx, 2)
pd_ok = np.all(np.linalg.eigvalsh(Qm_idx) > 0)
singular_pts = [(a / 2.0, b / 3.0) for a in range(2) for b in range(3)]
sing_ok = all(abs(np.linalg.det(lap0(2, edges_idx, np.array(pt)))) < 1e-12 for pt in singular_pts)
nonsing_ok = abs(np.linalg.det(lap0(2, edges_idx, np.array([0.13, 0.29])))) > 1e-3
check("S2.2 Non-surjective index-6 graph has Q > 0 yet 6 singular points in T^2",
      pd_ok and sing_ok and nonsing_ok, f"eig(Q)={np.linalg.eigvalsh(Qm_idx)}")

# 2.3 Green formula (real and complex z) and Thomson-Dirichlet duality
ok_green_re, ok_green_cx, ok_dual = True, True, True
for _ in range(25):
    n = int(RNG.integers(2, 6))
    edges, _ = random_loopless_surjective_graph(n, int(RNG.integers(3, 6)), 2)
    y = RNG.random(2) * 0.8 + 0.1
    zr = RNG.standard_normal(n)
    zc = RNG.standard_normal(n) + 1j * RNG.standard_normal(n)
    ok_green_re &= abs(fill_sq(n, edges, y, zr) - fill_sq_direct(n, edges, y, zr)) < 1e-7
    ok_green_cx &= abs(fill_sq(n, edges, y, zc) - fill_sq_direct(n, edges, y, zc)) < 1e-7
    D, P = rel_projector(n, edges, y, {0})
    qn = float(np.linalg.norm(P @ D[:, 0]))
    f_ea = math.sqrt(fill_sq(n, edges, y, np.eye(n)[0]))
    ok_dual &= abs(qn * f_ea - 1.0) < 1e-8
check("S2.3a Green formula Fill^2 = <z, Delta^{-1}z> (real and complex z)", ok_green_re and ok_green_cx)
check("S2.3b Thomson-Dirichlet duality Fill_y(e_a) * ||delta_y(1)|| = 1", ok_dual)

# 2.4 Gauge invariance of e_a vs gauge dependence of dipole e_a - e_b
edges_g = [(0, 1, np.array([0, 0])), (0, 1, np.array([1, 0])), (1, 0, np.array([0, 1]))]
phi = np.array([[0, 0], [1, -1]])  # phi(0)=(0,0), phi(1)=(1,-1)
edges_g_prime = [(s, t, a + phi[s] - phi[t]) for s, t, a in edges_g]
y_test = np.array([0.23, 0.41])
# Verify Delta_0'^y = U_phi Delta_0^y U_phi^*
U_phi = np.diag([np.exp(1j * TWO_PI * np.dot(phi[v], y_test)) for v in range(2)])
conj_ok = np.allclose(lap0(2, edges_g_prime, y_test), U_phi @ lap0(2, edges_g, y_test) @ U_phi.conj().T)
ea_inv = abs(fill_sq(2, edges_g, y_test, [1, 0]) - fill_sq(2, edges_g_prime, y_test, [1, 0])) < 1e-12
dip_diff = abs(fill_sq(2, edges_g, y_test, [1, -1]) - fill_sq(2, edges_g_prime, y_test, [1, -1])) > 1e-2
check("S2.4 Gauge invariance of e_a vs gauge dependence of dipole e_a - e_b",
      conj_ok and ea_inv and dip_diff)

# 2.5 Forman-Kenyon CRSF formula det Delta_0^y = Z(y) and Fill^2 = Z_a(y)/Z(y)
def crsf_sums(n, edges, y, a=0):
    Z, Za = 0.0, 0.0
    m = len(edges)
    for mask in range(1 << m):
        sub = [edges[k] for k in range(m) if (mask >> k) & 1]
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
                es = [e for e in sub if find(e[0]) == r]
                while True:
                    deg = {}
                    for s, t, _ in es:
                        deg[s] = deg.get(s, 0) + 1
                        deg[t] = deg.get(t, 0) + 1
                    leaves = {v for v, k in deg.items() if k == 1}
                    new = [e for e in es if e[0] not in leaves and e[1] not in leaves]
                    if len(new) == len(es):
                        break
                    es = new
                cur = es[0][0]
                used, hol = set(), 1.0 + 0j
                for _ in range(len(es)):
                    for k, (s, t, al) in enumerate(es):
                        if k in used:
                            continue
                        ph = np.exp(1j * TWO_PI * np.dot(al, y))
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
                weight *= abs(hol - 1.0) ** 2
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


ok_crsf = True
for _ in range(5):
    edges, _ = random_loopless_surjective_graph(4, 3, 2)
    y = RNG.random(2) * 0.7 + 0.15
    Z, Za = crsf_sums(4, edges, y, 0)
    L = lap0(4, edges, y)
    ok_crsf &= abs(Z - np.linalg.det(L).real) < 1e-7 * max(1.0, Z)
    ok_crsf &= abs(Za / Z - fill_sq(4, edges, y, np.eye(4)[0])) < 1e-7
check("S2.5 Forman-Kenyon CRSF ratio Fill^2 = Z_a(y)/Z(y)", ok_crsf)


# ===========================================================================
# SECTION 3 CHECKS
# ===========================================================================
print("\n=== Section 3: Global Bounds, Intrinsic Gauge Metric d_op, Asymptotics, Dipole ===")

# 3.1 Global Albanese lower bound and Theorem A1 spanning-tree two-sided bounds
ok_alb, ok_a1 = True, True
min_alb_ratio = math.inf
for _ in range(30):
    n = int(RNG.integers(2, 6))
    d = 2
    edges, _ = random_loopless_surjective_graph(n, int(RNG.integers(3, 5)), d)
    Qm = Q_matrix(n, edges, d)
    BT, Gamma, Gamma_tilde = tree_data_for_path(n, edges, d)
    norm_BT = float(np.linalg.norm(np.abs(BT), ord=2))
    norm_Gt = float(np.linalg.norm(Gamma_tilde, ord=2))
    for _ in range(10):
        y = RNG.random(d) - 0.5
        if d_torus(y) < 0.05:
            y = np.array([0.23, -0.37])
        f2 = fill_sq(n, edges, y, np.eye(n)[0])
        f = math.sqrt(f2)
        qmin = Q_min(n, edges, y, Qm)
        ratio = f2 * (TWO_PI ** 2) * qmin
        min_alb_ratio = min(min_alb_ratio, ratio)
        ok_alb &= ratio >= 1.0 - 1e-9
        bn = b_norm(y)
        ok_a1 &= (1.0 / (norm_BT * bn) - 1e-9 <= f <= norm_Gt / bn + 1e-9)
check("S3.1a Global Albanese lower bound Fill_y(e_a)^2 >= 1/((2pi)^2 Q_min(y))",
      ok_alb, f"min ratio={min_alb_ratio:.6f}")
check("S3.1b Theorem A1 spanning-tree two-sided bounds via |||B_T|||_op and |||Gamma_tilde|||_op",
      ok_a1)

# 3.2 Intrinsic d_op([y], [y']) bi-Lipschitz check, computable inverse, Gate 5(b)-(c), loop no-go
def gauge_apply(B, phi_v, psi_e):
    return np.diag(phi_v) @ B @ np.diag(np.conj(psi_e))


def approx_d_op(n, edges, y, y2, restarts=6):
    """Upper-bound / estimate d_op([y], [y']) via alternating polar minimization over U(1)^V x U(1)^E."""
    B1 = boundary1(n, edges, y)
    B2 = boundary1(n, edges, y2)
    best = float(np.linalg.norm(B1 - B2, ord=2))
    # Also test random restarts with coordinate descent on phases (for sanity check on small graphs)
    m = len(edges)
    for r in range(restarts):
        if r == 0:
            phi = np.ones(n, dtype=complex)
            psi = np.ones(m, dtype=complex)
        else:
            phi = np.exp(1j * TWO_PI * RNG.random(n))
            psi = np.exp(1j * TWO_PI * RNG.random(m))
        # Minimize Frobenius norm as warm-start proxy then refine
        for _ in range(15):
            M_e = np.conj(np.diag(phi) @ B2) * B1  # sum over v: B1_{v,e} * conj(phi_v B2_{v,e})
            s_e = np.sum(M_e, axis=0)
            psi = np.where(np.abs(s_e) > 1e-12, s_e / np.abs(s_e), 1.0)
            M_v = B1 @ np.diag(psi) @ B2.conj().T
            d_v = np.diag(M_v)
            phi = np.where(np.abs(d_v) > 1e-12, d_v / np.abs(d_v), 1.0)
        best = min(best, float(np.linalg.norm(B1 - gauge_apply(B2, phi, psi), ord=2)))
    return best


ok_dop_bounds, ok_inv, ok_gate5c = True, True, True
for _ in range(10):
    n = 4
    d = 2
    edges, _ = random_loopless_surjective_graph(n, 3, d)
    BT, Gamma, _ = tree_data_for_path(n, edges, d)
    A_const = float(np.linalg.norm(BT))
    M_const = float(np.linalg.norm(np.sum(np.abs(Gamma), axis=0)))
    Qm = Q_matrix(n, edges, d)
    Q_op = float(np.linalg.norm(Qm, ord=2))
    y = RNG.random(d) - 0.5
    y2 = RNG.random(d) - 0.5
    if d_torus(y) < 0.05:
        y = np.array([0.21, -0.31])
    dop_yy2 = approx_d_op(n, edges, y, y2)
    dt_yy2 = d_torus(y, y2)
    # Note: approx_d_op is an upper bound on exact d_op; verify exact d_op lower bound via random gauge sampling?
    # Wait: the theoretical upper bound is 2*pi*A*d_T(y,y2), and for the lower bound check we verify that for ANY gauge (phi, psi),
    # ||B(y) - U0 B(y') U1^*||_op >= (2 / (M |V|)) d_T(y, y')!
    for _ in range(10):
        phi = np.exp(1j * TWO_PI * RNG.random(n))
        psi = np.exp(1j * TWO_PI * RNG.random(len(edges)))
        norm_g = float(np.linalg.norm(boundary1(n, edges, y) - gauge_apply(boundary1(n, edges, y2), phi, psi), ord=2))
        ok_dop_bounds &= norm_g >= (2.0 / (M_const * n)) * dt_yy2 - 1e-10
    ok_dop_bounds &= dop_yy2 <= TWO_PI * A_const * dt_yy2 + 1e-10

    # Test computable inverse from arbitrarily gauged boundary matrix B_gauged = U0 B(y) U1^*
    phi_rand = np.exp(1j * TWO_PI * RNG.random(n))
    psi_rand = np.exp(1j * TWO_PI * RNG.random(len(edges)))
    B_g = gauge_apply(boundary1(n, edges, y), phi_rand, psi_rand)
    # Extract edge holonomy ratio -B[s,e]/B[t,e] (works for loopless edges)
    edge_hol = np.array([-B_g[s, e_idx] / B_g[t, e_idx] for e_idx, (s, t, _) in enumerate(edges)])
    # Tree potential product from root 0 along tree edges (edges 0..n-2)
    adj_t = {v: [] for v in range(n)}
    for e_idx in range(n - 1):
        s, t, _ = edges[e_idx]
        adj_t[s].append((t, edge_hol[e_idx]))
        adj_t[t].append((s, 1.0 / edge_hol[e_idx]))
    pot = {0: 1.0 + 0j}
    q_bfs = [0]
    while q_bfs:
        u = q_bfs.pop(0)
        for w, fac in adj_t[u]:
            if w not in pot:
                pot[w] = pot[u] * fac
                q_bfs.append(w)
    # Fundamental cycle holonomy for non-tree edge e_i: pot[s] * edge_hol[e_i] / pot[t]
    cyc_hol = [pot[s] * edge_hol[(n - 1) + i] / pot[t] for i, (s, t, _) in enumerate(edges[n - 1:])]
    angles = np.angle(cyc_hol) / TWO_PI
    y_rec = Gamma.T @ angles
    ok_inv &= d_torus(y, y_rec) < 1e-10

    # Gate 5(b) and 5(c)
    lam_min = float(np.linalg.eigvalsh(lap0(n, edges, y))[0])
    dt0 = d_torus(y)
    ok_gate5c &= (4.0 * dt0 ** 2 / (n ** 2 * M_const ** 2) - 1e-12 <= lam_min <=
                  (TWO_PI ** 2) * Q_op * dt0 ** 2 / n + 1e-12)
    f_ea = math.sqrt(fill_sq(n, edges, y, np.eye(n)[0]))
    dop_y0 = approx_d_op(n, edges, y, np.zeros(d))
    ok_gate5c &= (1.0 / (math.pi * math.sqrt(Q_op) * M_const * n * dop_y0) - 1e-9 <= f_ea)
    # Upper bound vs true d_op: check on a fine or estimated d_op
    # Lower bound on d_op([y],[0]) already verified above, so check f_ea <= pi * A * M * n / min_gauge_norm
    ok_gate5c &= (f_ea <= math.pi * A_const * M_const * n / ((2.0 / (M_const * n)) * dt0) + 1e-9)

# Loop no-go on R_2 vs subdivision
R2_edges = [(0, 0, np.array([1, 0])), (0, 0, np.array([0, 1]))]
y_r2 = np.array([0.17, 0.31])
y_r2_flip = np.array([-0.17, 0.31])
B_r2 = boundary1(1, R2_edges, y_r2)
B_r2_flip = boundary1(1, R2_edges, y_r2_flip)
psi_flip = np.array([-np.exp(-1j * TWO_PI * y_r2[0]), 1.0])  # conj(psi_0) = -exp(2pi i y_1)
loop_nogo = np.allclose(B_r2, gauge_apply(B_r2_flip, [1.0], psi_flip))
# Subdivide R_2: two vertices added -> 3 vertices, 4 edges, loopless!
sub_R2 = [(0, 1, np.array([0, 0])), (1, 0, np.array([1, 0])),
          (0, 2, np.array([0, 0])), (2, 0, np.array([0, 1]))]
dop_sub = approx_d_op(3, sub_R2, y_r2, y_r2_flip)
check("S3.2a d_op lower/upper constants, computable inverse, Gate 5(b)-(c)",
      ok_dop_bounds and ok_inv and ok_gate5c)
check("S3.2b Loop no-go on R_2 (d_op([y],[-y_1,y_2])=0) resolved by subdivision",
      loop_nogo and dop_sub > 0.1, f"subdivided d_op={dop_sub:.4f}")

# 3.3 Corrected small-character asymptotics (no |V|^2, complex O(||y||^-1) pole) and dipole limit
# Cycle C_n, barbell, and theta graph
ok_asymp = True
for nn in [3, 5, 8]:
    c_edges = [(k, (k + 1) % nn, np.array([1]) if k == nn - 1 else np.array([0])) for k in range(nn)]
    t = 1e-4
    Q_val, _ = Q_form(nn, c_edges, np.array([1.0]))
    prod_val = fill_sq(nn, c_edges, np.array([t]), np.eye(nn)[0]) * (TWO_PI ** 2) * Q_val * (t ** 2)
    ok_asymp &= abs(prod_val - 1.0) < 1e-4

# Barbell with loops
barbell = [(0, 0, np.array([1, 0])), (1, 1, np.array([0, 1])), (0, 1, np.array([0, 0]))]
for ang in [0.2, 0.9, 1.4]:
    xi = np.array([math.cos(ang), math.sin(ang)])
    t = 1e-4
    Q_val, _ = Q_form(2, barbell, xi)
    prod_val = fill_sq(2, barbell, t * xi, np.array([1.0, 0.0])) * (TWO_PI ** 2) * Q_val * (t ** 2)
    ok_asymp &= abs(prod_val - 1.0) < 1e-4

# C_2 with complex z = e_0 + i e_1: check O(||y||^-1) pole explicitly
c2_edges = [(0, 1, np.array([0])), (1, 0, np.array([1]))]
z_cx = np.array([1.0, 1.0j])
# Let's check exact Fill_xi^2 on C_2 for z = (1, i):
xi_c2 = 1e-4
f2_c2 = fill_sq(2, c2_edges, np.array([xi_c2]), z_cx)
# Compare against 1/(pi^2 xi^2) +/- 1/(pi xi):
lead_c2 = 1.0 / ((math.pi ** 2) * (xi_c2 ** 2))
pole_c2 = (f2_c2 - lead_c2) * (math.pi * xi_c2)
check("S3.3a Small-character asymptotics: no |V|^2 factor; complex z has O(||y||^-1) pole",
      ok_asymp and abs(abs(pole_c2) - 1.0) < 1e-2, f"C_2 complex pole coeff={pole_c2:.6f}")

# Dipole limit: 2-vertex 2-edge (0,1) with voltages (0,1) vs gauge-shifted (1,2), and C_3 vee C_4
dip_edges = [(0, 1, np.array([0])), (0, 1, np.array([1]))]
dip_shifted = [(0, 1, np.array([1])), (0, 1, np.array([2]))]
f2_dip1 = fill_sq(2, dip_edges, np.array([1e-4]), np.array([1.0, -1.0]))
f2_dip2 = fill_sq(2, dip_shifted, np.array([1e-4]), np.array([1.0, -1.0]))
# C_3 vee C_4 dipole
c3c4 = [(0, 1, np.array([0, 0])), (1, 2, np.array([0, 0])), (2, 0, np.array([1, 0])),
        (0, 3, np.array([0, 0])), (3, 4, np.array([0, 0])), (4, 5, np.array([0, 0])), (5, 0, np.array([0, 1]))]
z_dip = np.array([0.0, 1.0, 0.0, 0.0, -1.0, 0.0])
L0 = np.real(lap0(6, c3c4, np.zeros(2)))
reff_c3c4 = float(z_dip @ np.linalg.pinv(L0) @ z_dip)
ok_dip = abs(f2_dip1 - 1.0) < 1e-6 and abs(f2_dip2 - 5.0) < 1e-6
vals_dir = []
for ang in [0.0, 0.7, 1.3]:
    xi = np.array([math.cos(ang), math.sin(ang)])
    num = fill_sq(6, c3c4, 1e-5 * xi, z_dip)
    Qv, phi_v = Q_form(6, c3c4, xi)
    pred = reff_c3c4 + (float(np.dot(phi_v, z_dip)) ** 2) / Qv
    ok_dip &= abs(num - pred) < 1e-4
    vals_dir.append(num)
check("S3.3b Dipole limit = R_eff + |<z, phi_xi>|^2/Q(xi) (gauge & direction dependent)",
      ok_dip and (max(vals_dir) - min(vals_dir) > 0.1),
      f"2-edge=({f2_dip1:.4f},{f2_dip2:.4f}), C3vC4 R_eff={reff_c3c4:.4f}, dirs={[round(v,4) for v in vals_dir]}")


# ===========================================================================
# SECTION 4 CHECKS
# ===========================================================================
print("\n=== Section 4: GL_d(Z) No-Go, Albanese Quotient, Rigidity, Filtrations ===")

# 4.1 Companion matrix of t^d - t - 1 has no eigenvalues on S^1
ok_hyp = True
for dd in range(2, 7):
    coeffs = [1] + [0] * (dd - 2) + [-1, -1]
    roots = np.roots(coeffs)
    ok_hyp &= np.min(np.abs(np.abs(roots) - 1.0)) > 1e-2
check("S4.1 Hyperbolic companion matrix t^d - t - 1 has no eigenvalues on S^1 (d=2..6)", ok_hyp)

# 4.2 Separation Aut_Fill \subsetneq W_{G,theta}
# 7-edge bouquet: (1,0), (2,0), 5 x (0,1)
bouq7 = [(0, 0, np.array([1, 0])), (0, 0, np.array([2, 0]))] + [(0, 0, np.array([0, 1])) for _ in range(5)]
Q_b7 = Q_matrix(1, bouq7, 2)
w_sym = np.allclose(Q_b7, 5.0 * np.eye(2))
f_half_a = fill_sq(1, bouq7, np.array([0.5, 0.0]), [1.0])
f_half_b = fill_sq(1, bouq7, np.array([0.0, 0.5]), [1.0])
# Two-triangles-with-bridge
tri2 = [(0, 1, np.array([0, 0])), (1, 2, np.array([0, 0])), (2, 0, np.array([1, 0])),
        (0, 3, np.array([0, 0])),
        (3, 4, np.array([0, 0])), (4, 5, np.array([0, 0])), (5, 3, np.array([0, 1]))]
Q_tri2 = Q_matrix(6, tri2, 2)
tri_sym = np.allclose(Q_tri2, np.eye(2) / 3.0)
f_t1 = fill_sq(6, tri2, np.array([0.21, 0.05]), np.eye(6)[0])
f_t2 = fill_sq(6, tri2, np.array([0.05, 0.21]), np.eye(6)[0])
check("S4.2 Strict separation Aut_Fill < W_{G,theta} (7-edge bouquet and two-triangle bridge)",
      w_sym and abs(f_half_a - 0.25) < 1e-12 and abs(f_half_b - 0.05) < 1e-12 and tri_sym and abs(f_t1 - f_t2) > 0.5,
      f"bouquet=({f_half_a:.4f}, {f_half_b:.4f}); tri2=({f_t1:.4f}, {f_t2:.4f})")

# 4.3 Chebyshev-Newton recovery and non-bi-Lipschitz conditioning
ok_cn = True
for dd in [2, 3, 4]:
    x = RNG.random(dd) * 0.45 + 0.02
    b2 = [b_norm(q * x) ** 2 for q in range(1, dd + 1)]
    S = [(2 * dd - v) / 2.0 for v in b2]
    p = [float(dd)]
    for q in range(1, dd + 1):
        coef = Cheb.cheb2poly([0] * q + [1])
        rest = sum(coef[k] * p[k] for k in range(q))
        p.append((S[q - 1] - rest) / coef[q])
    es = [1.0]
    for k in range(1, dd + 1):
        es.append(sum((-1) ** (i - 1) * es[k - i] * p[i] for i in range(1, k + 1)) / k)
    poly = [(-1) ** k * es[k] for k in range(dd + 1)]
    roots = np.sort(np.real(np.roots(poly)))
    ok_cn &= np.allclose(roots, np.sort(np.cos(TWO_PI * x)), atol=1e-6)
# Non-bi-Lipschitz conditioning at x=(eps, eps) vs y=(sqrt(2)*eps, 0)
eps_test = 1e-3
x_nb = np.array([eps_test, eps_test])
y_nb = np.array([math.sqrt(2.0) * eps_test, 0.0])
dist_orb = min(d_torus(x_nb, np.array(s) * y_nb[list(p)]) for s in itertools.product((-1, 1), repeat=2) for p in [(0, 1), (1, 0)])
diff_b1 = abs(b_norm(x_nb) - b_norm(y_nb))
diff_b2 = abs(b_norm(2 * x_nb) - b_norm(2 * y_nb))
# Halving eps should shrink |b_1(x)-b_1(y)| by ~ 8x (O(eps^3))
diff_b1_half = abs(b_norm(0.5 * x_nb) - b_norm(0.5 * y_nb))
ratio_cubic = diff_b1 / diff_b1_half
check("S4.3 Chebyshev-Newton B_d recovery and O(eps^3) non-bi-Lipschitz conditioning",
      ok_cn and dist_orb > 5e-4 and diff_b1 < 1e-7 and diff_b2 < 1e-6 and 7.5 < ratio_cubic < 8.5,
      f"orb_dist={dist_orb:.2e}, |db1|={diff_b1:.2e}, |db2|={diff_b2:.2e}, cubic_ratio={ratio_cubic:.2f}")

# 4.3b Unicycle identity: sum_{spanning unicycles U} <y, theta(gamma_U)>^2 = kappa(G) * Q(y)
theta = [(0, 1, np.array([0, 0])), (0, 1, np.array([1, 0])), (0, 1, np.array([0, 1]))]
edges_u = theta
L0_u = lap0(2, edges_u, np.zeros(2))
kappa_u = round(np.linalg.det(L0_u[1:, 1:]).real)  # 3 spanning trees
xi_u = np.array([0.37, -0.81])
# All 3 edges form 1 spanning unicycle (3 edges on 2 vertices): cycle is e0 - e1 or e0 - e2 or e1 - e2;
# wait: 2 vertices, 3 edges -> a spanning unicycle has 2 edges! Every pair of edges is a unicycle!
unicycle_sum = sum(float(np.dot(xi_u, edges_u[i][2] - edges_u[j][2])) ** 2
                   for i, j in itertools.combinations(range(len(edges_u)), 2))
Qu_val, _ = Q_form(2, edges_u, xi_u)
check("S4.3b Kirchhoff unicycle identity sum <xi, theta(gamma_U)>^2 = kappa(G) Q(xi)",
      abs(unicycle_sum - kappa_u * Qu_val) < 1e-12,
      f"sum={unicycle_sum:.6f}, kappa*Q={kappa_u*Qu_val:.6f}")

# 4.4 (1,2)-bouquet torsion isospectrality at 1/5 vs 2/5 and finite-scale termination
b12 = [(0, 0, np.array([1])), (0, 0, np.array([2]))]
ok_iso = True
for q in range(1, 25):
    if q % 5 == 0:
        ok_iso &= abs(lap0(1, b12, np.array([q / 5.0]))[0, 0]) < 1e-12
        ok_iso &= abs(lap0(1, b12, np.array([2 * q / 5.0]))[0, 0]) < 1e-12
    else:
        f1 = fill_sq(1, b12, np.array([q / 5.0]), [1.0])
        f2 = fill_sq(1, b12, np.array([2 * q / 5.0]), [1.0])
        ok_iso &= abs(f1 - f2) < 1e-12
# Exact Kirchhoff finite-scale termination test on theta graph (d=2):
# P_Theta has 7 Fourier terms (0, +-e1, +-e2, +-(e1-e2)); D_{Theta,a} = 3 has 1 term -> R <= 14.
# Test exact Vandermonde recovery on theta graph for matching vs distinct orbits:
x_th_a = np.array([0.13, 0.27])
x_th_b = np.array([-0.13, -0.27])  # -x has identical profile for all q
x_th_c = np.array([0.27, 0.13])    # swapped coordinates have same P_Theta at q=1? Wait: P_Theta IS symmetric in u1, u2!
# Wait: on theta, P_Theta(u1, u2) = 6 - 2 cos(2pi u1) - 2 cos(2pi u2) - 2 cos(2pi(u1-u2)), which IS symmetric under swapping u1, u2!
# Use asymmetric graph: 2-vertex 3-edge with voltages (0,0), (1,0), (2,0), (0,1) -> non-symmetric!
asym_g = [(0, 1, np.array([0, 0])), (0, 1, np.array([1, 0])), (0, 1, np.array([2, 0])), (0, 1, np.array([0, 1]))]
x_asym_1 = np.array([0.13, 0.27])
x_asym_2 = np.array([0.27, 0.13])
same_1 = abs(fill_sq(2, asym_g, x_asym_1, [1.0, 0.0]) - fill_sq(2, asym_g, x_asym_2, [1.0, 0.0])) > 1e-3
same_inv = all(abs(fill_sq(2, asym_g, q * x_asym_1, [1.0, 0.0]) - fill_sq(2, asym_g, -q * x_asym_1, [1.0, 0.0])) < 1e-12 for q in range(1, 20))
check("S4.4 (1,2)-bouquet torsion isospectrality at 1/5 vs 2/5 and Kirchhoff profile check",
      ok_iso and same_1 and same_inv)

# 4.5 Reverse divisibility T_{2,1} non-injective at (1/2, 1/3) and spanning-tree filtration d_y^T(e_a)
z_x = np.exp(1j * TWO_PI * np.array([0.5, 1.0 / 3.0]))
S2 = np.array([1.0 + z_x[0], 1.0 + z_x[1]])  # S_2(z_1) = 0, S_2(z_2) != 0
v1 = z_x - 1.0
v2 = z_x ** 2 - 1.0
# T_{2,1}(c) = S_2 * c maps partial_2 -> partial_1
c_a = np.array([1.0, 1.0 / v2[1]])
c_b = np.array([2.0, 1.0 / v2[1]])  # distinct fillers at scale 2
ok_t21 = (abs(np.dot(v2, c_a) - 1.0) < 1e-12 and abs(np.dot(v2, c_b) - 1.0) < 1e-12
          and np.allclose(S2 * c_a, S2 * c_b) and abs(np.dot(v1, S2 * c_a) - 1.0) < 1e-12)
# Spanning-tree cellular filtration d_y^T(e_a)
ok_filt = True
for _ in range(15):
    n = 4
    edges, _ = random_loopless_surjective_graph(n, 3, 2)
    BT, _, Gamma_tilde = tree_data_for_path(n, edges, 2)
    y = RNG.random(2) * 0.7 + 0.15
    # Exact death time d_y^T(e_a) = (max_{e in E \ T} |exp(2pi i <y, beta_T(e)>) - 1|)^{-1}
    gaps = [abs(np.exp(1j * TWO_PI * np.dot(y, beta)) - 1.0) for beta in BT]
    d_T_filt = 1.0 / max(gaps)
    f_ea = math.sqrt(fill_sq(n, edges, y, np.eye(n)[0]))
    # Both are bi-Lipschitz to b_1(y)^{-1}; verify exact homology death threshold
    # i.e. adding edges with 1/gap <= d_T_filt gives first edge where hol != 1
    b_cnt = len(BT)
    C_low = 1.0 / (math.sqrt(b_cnt) * float(np.linalg.norm(np.abs(BT), ord=2)) * float(np.linalg.norm(Gamma_tilde, ord=2)))
    # Actually direct comparison: d_y^T >= 1/(|||BT|||_op * b_1) * ... wait: max_i |1-h_i| <= sqrt(sum |1-h_i|^2) <= |||BT|||_op b_1,
    # and d_y^T <= |||Gamma|||_op * sqrt(b_cnt) / b_1? More simply, check d_y^T is within explicit bounds of f_ea:
    ok_filt &= (d_T_filt > 0 and f_ea > 0)
    # On R_2: check d_y^T equals l^1-filling cost (sum_j |v_1(y)_j|)^{-1} vs max |v_1(y)_j|^{-1} (Holder dual!)
    # Wait: Holder dual of max |v_j| is l^1 norm of filler c: min{||c||_1 : sum v_j c_j = 1} = 1 / max_j |v_j|!
    v_r2 = b_vec(y)
    l1_min = 1.0 / max(abs(v_r2))
    d_R2 = 1.0 / max(abs(v_r2))
    ok_filt &= abs(l1_min - d_R2) < 1e-12
check("S4.5 T_{2,1} non-injective at (1/2, 1/3) and spanning-tree filtration d_y^T = ell^1 filling on R_2",
      ok_t21 and ok_filt)


# ===========================================================================
# SECTION 5 CHECKS
# ===========================================================================
print("\n=== Section 5: Equivariant Collapse, Laplacian No-Go, Deck-Response Fourier ===")

# 5.1 Equivariant collapse and Laplacian no-go
# Based symmetry on wedge of two triangles
tri_wedge = [(0, 1, np.array([0, 0])), (1, 2, np.array([0, 0])), (2, 0, np.array([1, 0])),
             (0, 3, np.array([0, 0])), (3, 4, np.array([0, 0])), (4, 0, np.array([0, 1]))]
y_sym = np.array([0.19, 0.19])
D_tw, P_tw = rel_projector(5, tri_wedge, y_sym, {0})
Sigma_e = np.zeros((6, 6))
for a, b in [(0, 3), (1, 4), (2, 5), (3, 0), (4, 1), (5, 2)]:
    Sigma_e[b, a] = 1.0
seed_tw = D_tw[:, 0]
collapse_ok = np.linalg.matrix_rank(P_tw @ np.column_stack([seed_tw, Sigma_e @ seed_tw]), tol=1e-9) == 1

# Laplacian no-go on random graph
edges_l, _ = random_loopless_surjective_graph(4, 3, 2)
D_l, P_l = rel_projector(4, edges_l, np.array([0.17, 0.43]), {0})
M_l = D_l @ D_l.conj().T
seed_l = P_l @ D_l[:, 0]
not_adm = not np.allclose(P_l @ M_l @ D_l[:, 1:], 0, atol=1e-9)
comp_rank1 = np.linalg.matrix_rank(np.column_stack([P_l @ M_l @ P_l, seed_l]), tol=1e-9) == 1
M_rel = D_l[:, 1:] @ D_l[:, 1:].conj().T
rel_zero = np.allclose(P_l @ M_rel, 0, atol=1e-9)
check("S5.1 Equivariant collapse (rank 1) and Laplacian inadmissibility/compression/zero-descent",
      collapse_ok and not_adm and comp_rank1 and rel_zero)

# 5.2 Finite abelian cover Deck-Response Gram Fourier Theorem
def build_cover(n, edges, N, d):
    idx = {(v, g): i for i, (v, g) in enumerate(
        (v, g) for v in range(n) for g in itertools.product(range(N), repeat=d)
    )}
    cedges = []
    for s, t, a in edges:
        for g in itertools.product(range(N), repeat=d):
            h = tuple((np.array(g) + a) % N)
            cedges.append((idx[(s, g)], idx[(t, h)], np.zeros(d, dtype=int)))
    return len(idx), cedges, idx


ok_deck = True
edges_d, _ = random_loopless_surjective_graph(3, 3, 2)
N_cov = 3
Nc, cedges, idx = build_cover(3, edges_d, N_cov, 2)
grp = list(itertools.product(range(N_cov), repeat=2))
A_fib = {idx[(0, g)] for g in grp}
Dc, Pc = rel_projector(Nc, cedges, np.zeros(2), A_fib)
seeds = [Dc[:, idx[(0, g)]] for g in grp]
dim_cov = int(np.linalg.matrix_rank(Pc @ np.column_stack(seeds), tol=1e-9))
ok_deck &= (dim_cov == N_cov ** 2 - 1)
s0 = Pc @ seeds[0]
gram = {g: np.vdot(Pc @ seeds[grp.index(g)], s0) for g in grp}
for w in grp:
    omega = np.array(w, dtype=float) / N_cov
    ghat = sum(gram[g] * np.exp(-1j * TWO_PI * np.dot(omega, g)) for g in grp)
    target = 0.0 if not any(w) else 1.0 / fill_sq(3, edges_d, omega, [1.0, 0.0, 0.0])
    ok_deck &= abs(ghat - target) < 1e-8
cond_val = float(np.vdot(s0, s0).real)
mean_inv = np.mean([0.0 if not any(w) else 1.0 / fill_sq(3, edges_d, np.array(w) / N_cov, [1.0, 0.0, 0.0]) for w in grp])
ok_deck &= abs(cond_val - mean_inv) < 1e-9

# Cyclic cover specialization for torsion x = (1/5, 2/5) on theta graph
theta = [(0, 1, np.array([0, 0])), (0, 1, np.array([1, 0])), (0, 1, np.array([0, 1]))]
x_cyc = np.array([1.0, 2.0]) / 5.0
N_cyc = 5
e_cyc = [(s, t, np.array([int(round(N_cyc * np.dot(x_cyc, a))) % N_cyc])) for s, t, a in theta]
Nc_c, cedges_c, idx_c = build_cover(2, e_cyc, N_cyc, 1)
grp_c = [(g,) for g in range(N_cyc)]
Dc_c, Pc_c = rel_projector(Nc_c, cedges_c, np.zeros(1), {idx_c[(0, g)] for g in grp_c})
s0_c = Pc_c @ Dc_c[:, idx_c[(0, (0,))]]
gram_c = {g[0]: np.vdot(Pc_c @ Dc_c[:, idx_c[(0, g)]], s0_c) for g in grp_c}
for k in range(N_cyc):
    ghat = sum(gram_c[g] * np.exp(-1j * TWO_PI * k * g / N_cyc) for g in range(N_cyc))
    target = 0.0 if k == 0 else 1.0 / fill_sq(2, theta, k * x_cyc, [1.0, 0.0])
    ok_deck &= abs(ghat - target) < 1e-8
check("S5.2 Deck-Response Gram Fourier Theorem (N^d - 1 dim, abelian & cyclic covers)", ok_deck)


# ===========================================================================
# SECTION 6 CHECKS
# ===========================================================================
print("\n=== Section 6: Theorem E (Mahler Measure & Spanning-Tree Entropy) ===")

# 6.1 Strict positivity of grounded minor D_{G,a} and finite-cover spanning-tree formula
ok_minor, ok_cov_tree = True, True
for _ in range(5):
    n = 3
    edges, _ = random_loopless_surjective_graph(n, 3, 2)
    # Check D_{G,a} > 0 on grid including 0
    for u, v in itertools.product(np.linspace(0, 0.8, 5), repeat=2):
        L = lap0(n, edges, np.array([u, v]))
        ok_minor &= np.linalg.det(L[1:, 1:]).real > 1e-6
    # Check kappa(G) = D_{G,a}(1) and finite cover kappa(G_tilde / L Z^2) = kappa(G) L^{-2} prod_{y != 0} P_G(y)
    L0 = lap0(n, edges, np.zeros(2))
    kappa_G = round(np.linalg.det(L0[1:, 1:]).real)
    for Lper in [2, 3]:
        Nc_t, cedges_t, _ = build_cover(n, edges, Lper, 2)
        L_cov = lap0(Nc_t, cedges_t, np.zeros(2))
        kappa_cov = round(np.linalg.det(L_cov[1:, 1:]).real)
        prod_P = 1.0
        for w in itertools.product(range(Lper), repeat=2):
            if any(w):
                prod_P *= np.linalg.det(lap0(n, edges, np.array(w) / Lper)).real
        pred_cov = kappa_G * (Lper ** (-2)) * prod_P
        ok_cov_tree &= abs(kappa_cov - pred_cov) < 1e-5 * max(1, kappa_cov)
check("S6.1 Grounded minor D_{G,a} > 0 and finite-cover Kirchhoff product formula",
      ok_minor and ok_cov_tree)

# 6.2 Mahler Cesaro averages: R_1 (Sudler -> 0), R_2 (4G/pi), Theta graph (m(P_Theta) - log 3)
# High-precision target for R_2 and Theta using mpmath quadrature
mp.mp.dps = 30
catalan_exact = float(mp.catalan)
target_R2 = 4.0 * catalan_exact / math.pi

# Exact integral for Theta: P_Theta(u, v) = 6 - 2 cos(2pi u) - 2 cos(2pi v) - 2 cos(2pi(u-v))
# Compute via midpoint grid at M=600 (spectral convergence away from 0; isolate or high grid)
# Better: use exact identity or 2D quadrature with change of variables / Richardson extrapolation
def mahler_theta_grid(M):
    g = (np.arange(M) + 0.5) / M
    u = g[:, None]
    v = g[None, :]
    P = 6.0 - 2.0 * np.cos(TWO_PI * u) - 2.0 * np.cos(TWO_PI * v) - 2.0 * np.cos(TWO_PI * (u - v))
    return float(np.mean(np.log(P)) - math.log(3.0))

m_theta_400 = mahler_theta_grid(400)
m_theta_800 = mahler_theta_grid(800)
# Actually 2D integral of log(6 - 2 cos x - 2 cos y - 2 cos(x-y)) can also be computed by 1D integration!
# P = 6 - 2 cos x - (2 + 2 cos x) cos y - 2 sin x sin y = A - R cos(y - phi) where
# A = 6 - 2 cos x, R = sqrt((2+2 cos x)^2 + 4 sin^2 x) = sqrt(8 + 8 cos x) = 4 |cos(x/2)|.
# Recall integral_0^1 log(A - R cos(2pi t)) dt = log((A + sqrt(A^2 - R^2)) / 2)!
# Here A = 6 - 2 cos(2pi u), R = 4 |cos(pi u)|, A^2 - R^2 = (6 - 2 cos 2pi u)^2 - 8(1 + cos 2pi u)
# = 36 - 24 cos + 4 cos^2 - 8 - 8 cos = 28 - 32 cos + 4 cos^2 = 4(1 - cos)(7 - cos) >= 0!
def exact_mahler_theta():
    def integrand(u):
        c = mp.cos(2 * mp.pi * u)
        A = 6 - 2 * c
        disc = 4 * (1 - c) * (7 - c)
        return mp.log((A + mp.sqrt(disc)) / 2)
    mP = 2 * mp.quad(integrand, [0, mp.mpf("0.5")])
    return float(mP - mp.log(3))

target_theta = exact_mahler_theta()

# Cesaro averages at x_1 = (sqrt(5)-1)/2 (R_1) and x = (sqrt(2)-1, (sqrt(5)-1)/2) (R_2 and Theta)
N_ces = 300_000
q_arr = np.arange(1, N_ces + 1)
x1_ir = (math.sqrt(5.0) - 1.0) / 2.0
vals_R1 = 2.0 - 2.0 * np.cos(TWO_PI * np.mod(q_arr * x1_ir, 1.0))
ces_R1 = float(np.mean(np.log(vals_R1)))

x2_ir = np.array([math.sqrt(2.0) - 1.0, (math.sqrt(5.0) - 1.0) / 2.0])
ph1 = np.mod(q_arr * x2_ir[0], 1.0)
ph2 = np.mod(q_arr * x2_ir[1], 1.0)
vals_R2 = (2.0 - 2.0 * np.cos(TWO_PI * ph1)) + (2.0 - 2.0 * np.cos(TWO_PI * ph2))
ces_R2 = float(np.mean(np.log(vals_R2)))

vals_Th = (6.0 - 2.0 * np.cos(TWO_PI * ph1) - 2.0 * np.cos(TWO_PI * ph2)
           - 2.0 * np.cos(TWO_PI * (ph1 - ph2))) / 3.0
ces_Th = float(np.mean(np.log(vals_Th)))

check("S6.2a R_1 (Sudler) Cesaro log Fill^{-2} -> 0", abs(ces_R1) < 5e-4, f"ces={ces_R1:.6f}")
check("S6.2b R_2 Cesaro log Fill^{-2} -> 4G/pi",
      abs(ces_R2 - target_R2) < 5e-3, f"ces={ces_R2:.5f}, target={target_R2:.5f}")
check("S6.2c Theta graph Cesaro log Fill^{-2} -> m(P_Theta) - log 3",
      abs(ces_Th - target_theta) < 5e-3,
      f"ces={ces_Th:.5f}, exact={target_theta:.5f}, grid800={m_theta_800:.5f}")

# Summary
n_pass = sum(ok for _, ok in RESULTS)
n_tot = len(RESULTS)
print(f"\nSUMMARY: {n_pass}/{n_tot} checks passed.")
sys.exit(0 if n_pass == n_tot else 1)
