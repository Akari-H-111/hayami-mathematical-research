#!/usr/bin/env python3
"""Exact Verification Script for Information Topology Paper III, Section 2.

Run with:
    ~/mamba/envs/arithscope/bin/python -B papers/information-topology/paper3/scripts/verify_p3_spectral.py

Verifies:
  1. DVR / t-adic Spectral-Sequence Dictionary Theorem (thm:p3-dictionary): independent
     Toeplitz Bockstein rank calculation of rank(d^r : E^r_{k+1} -> E^r_k) vs exact
     Q[[eps]] (or Q(zeta_6)[[eps]]) Smith normal form elementary divisors {e_j >= 1},
     including rank drops (rho_xi < rho_{k+1}) and mixed exponents.
  2. Borromean rings: 2x2 minors vanishing along {y_i = 0}, generic rays vs coordinate
     rays vs axis-plane rays.
  3. Whitehead link (2-bridge b(8,3)): exact Fox calculus, multivariable Alexander
     polynomial, degree-4 Magnus expansion (4-fold Milnor invariant), Q[[eps]] SNF,
     Bockstein spectral sequence (d^1=0, d^2=0, d^3=1), coordinate-ray rank drop, and
     numeric SVD slopes.
  4. 4-step filiform nilmanifold M_5 and presentation 2-complex X_{fil,4}^(2):
     exact Fox SNF and Toeplitz Bockstein ranks (exp [0,0,0,4] on xi=(1,0) vs [0,0,0,2]
     generically), plus full 5-manifold Chevalley-Eilenberg Farber complex in all degrees.
  5. Heisenberg vee T^2: mixed exponents [0, 1, 2], rank drops on sub-torus rays,
     Bockstein pages d^1 and d^2, and numeric SVD slope = max(e_j) = 2.
  6. Extensions:
     (a) Torsion-point non-formality at y_0 = 1/6 (knot 8_20 / cyclic (t^2-t+1)^2 module):
         r_1(1; 0) = 0 (G is 1-formal), r_1(1; 1/6) = 2 over Q(zeta_6)[[eps]], and in the
         6-fold cyclic cover X_6, r_1^{X_6}(1; 0) = 2 certifies non-1-formality of G_6
         and N^2 congruence-cover filling growth along 6 | N and gcd(6, N) = 1.
     (b) Higher-degree non-formality: (T^2 vee S^3) U e^4_{(t_1-1)^2} has 1-formal pi_1 = Z^2
         yet r_3((1,1); 0) = r_3((1,0); 0) = 2 and d^2_{4->3} = 1, obstructing formality.
"""
from __future__ import annotations

import itertools
import math
import sys
from fractions import Fraction

import numpy as np
import sympy as sp

if not __debug__:
    sys.exit("Run without -O.")

TWO_PI_I = 2j * math.pi
RESULTS = {"pass": 0, "fail": []}


def check(name, ok, detail=""):
    ok = bool(ok)
    print(("PASS " if ok else "FAIL ") + name + (f"  [{detail}]" if detail else ""))
    if ok:
        RESULTS["pass"] += 1
    else:
        RESULTS["fail"].append(name)


# --------------------------------------------------------------------------- Laurent & Fox

def padd(p, q, sign=1):
    r = dict(p)
    for g, c in q.items():
        r[g] = r.get(g, 0) + sign * c
        if r[g] == 0:
            del r[g]
    return r


def pmul(p, q):
    r = {}
    for g, a in p.items():
        for h, b in q.items():
            k = tuple(x + y for x, y in zip(g, h))
            r[k] = r.get(k, 0) + a * b
            if r[k] == 0:
                del r[k]
    return r


def pspec(p, y):
    return sum(c * np.exp(TWO_PI_I * np.dot(g, y)) for g, c in p.items()) if p else 0.0


def mat_spec(P, y):
    return np.array([[pspec(p, y) for p in row] for row in P], dtype=complex)


def mat_mul_poly(P, Q):
    n, m, l = len(P), len(Q), len(Q[0])
    out = [[{} for _ in range(l)] for _ in range(n)]
    for i in range(n):
        for j in range(l):
            acc = {}
            for k in range(m):
                acc = padd(acc, pmul(P[i][k], Q[k][j]))
            out[i][j] = acc
    return out


def parse_word(s):
    return [(ch.lower(), 1 if ch.islower() else -1) for ch in s.split()]


def fox(word, x, marks, d):
    p = np.zeros(d, dtype=int)
    out = {}
    for g, e in word:
        if e == 1:
            if g == x:
                k = tuple(int(v) for v in p)
                out[k] = out.get(k, 0) + 1
            p = p + marks[g]
        else:
            p = p - marks[g]
            if g == x:
                k = tuple(int(v) for v in p)
                out[k] = out.get(k, 0) - 1
    return {k: v for k, v in out.items() if v != 0}


def presentation_complex(gens, relators, marks, d):
    zero = tuple([0] * d)
    D1 = [[padd({tuple(int(v) for v in marks[g]): 1}, {zero: 1}, -1) for g in gens]]
    D2 = [[fox(r, g, marks, d) for r in relators] for g in gens]
    return D1, D2


def unit_marks(names, d, zero=()):
    marks = {}
    for i, g in enumerate(names):
        v = np.zeros(d, dtype=int)
        v[i] = 1
        marks[g] = v
    for g in zero:
        marks[g] = np.zeros(d, dtype=int)
    return marks


def chain_ok(D1, D2):
    prod = mat_mul_poly(D1, D2)
    return all(not p for row in prod for p in row)


def sv(A):
    return np.linalg.svd(A, compute_uv=False)


def smallest_positive_sv(A, rank):
    s = np.sort(sv(A))[::-1]
    if rank == 0:
        return 0.0, (s[0] if len(s) else 0.0)
    return s[rank - 1], (s[rank] if rank < len(s) else 0.0)


def numeric_slope(P, xi, rank, y0=None):
    xi = np.asarray(xi, dtype=float)
    xi = xi / np.linalg.norm(xi)
    if y0 is None:
        y0 = np.zeros_like(xi)
    else:
        y0 = np.asarray(y0, dtype=float)
    ts = np.logspace(-3.2, -2.2, 6)
    vals = [smallest_positive_sv(mat_spec(P, y0 + t * xi), rank)[0] for t in ts]
    return float(np.polyfit(np.log(ts), np.log(vals), 1)[0])


# --------------------------------------------------------------------------- Exact DVR / SNF + Toeplitz Bockstein

def mono_series(k, prec):
    return [Fraction(math.comb(k, n)) if k >= 0 else Fraction((-1) ** n * math.comb(-k + n - 1, n))
            for n in range(prec)]


def poly_series_exact(p, xi, prec, base_subs=None):
    """Expand p(y0 + t*xi) in eps = e^{2 pi i t} - 1 over Q or SymPy exact field."""
    if base_subs is None:
        acc = [Fraction(0)] * prec
        for g, c in p.items():
            k = int(np.dot(g, xi))
            m = mono_series(k, prec)
            for n in range(prec):
                acc[n] += c * m[n]
        return acc
    else:
        acc = [sp.Integer(0)] * prec
        for g, c in p.items():
            k = int(np.dot(g, xi))
            z0 = sp.Integer(1)
            for idx, val in enumerate(base_subs):
                if g[idx] != 0:
                    z0 *= val ** int(g[idx])
            z0 = sp.expand(z0)
            m = mono_series(k, prec)
            for n in range(prec):
                if m[n] != 0:
                    acc[n] = sp.expand(acc[n] + c * z0 * sp.Rational(m[n].numerator, m[n].denominator))
        return acc


def smith_exponents_series(A, prec):
    """Exact SNF over K[[eps]] for a matrix A of series lists (Fraction or SymPy exact)."""
    rows, cols = len(A), len(A[0])
    A = [[list(entry) for entry in row] for row in A]
    is_sym = isinstance(A[0][0][0], sp.Expr)
    zero = sp.Integer(0) if is_sym else Fraction(0)
    exps, avail = [], prec
    R, C = list(range(rows)), list(range(cols))
    while R and C:
        best = None
        for i in R:
            for j in C:
                if is_sym:
                    o = None
                    for n in range(avail):
                        val = sp.simplify(A[i][j][n])
                        A[i][j][n] = val
                        if val != 0:
                            o = n
                            break
                else:
                    o = next((n for n, x in enumerate(A[i][j][:avail]) if x != 0), None)
                if o is not None and (best is None or o < best[0]):
                    best = (o, i, j)
        if best is None:
            break
        r, pi, pj = best
        exps.append(r)
        piv = A[pi][pj]
        unit = piv[r:avail]
        inv = [zero] * len(unit)
        inv[0] = (1 / unit[0]) if not is_sym else sp.simplify(1 / unit[0])
        for n in range(1, len(unit)):
            s = sum(unit[m] * inv[n - m] for m in range(1, n + 1))
            inv[n] = (-s / unit[0]) if not is_sym else sp.simplify(-s / unit[0])
        newavail = avail - r
        for i in R:
            if i == pi:
                continue
            a = A[i][pj]
            f = [a[r + n] for n in range(newavail)]
            if is_sym:
                f = [sp.simplify(sum(f[m] * inv[n - m] for m in range(n + 1))) for n in range(newavail)]
            else:
                f = [sum(f[m] * inv[n - m] for m in range(n + 1)) for n in range(newavail)]
            for j in C:
                rowp = A[pi][j]
                if is_sym:
                    A[i][j] = [sp.simplify(A[i][j][n] - sum(f[m] * rowp[n - m] for m in range(n + 1)))
                               for n in range(newavail)] + [zero] * (prec - newavail)
                else:
                    A[i][j] = [A[i][j][n] - sum(f[m] * rowp[n - m] for m in range(n + 1))
                               for n in range(newavail)] + [zero] * (prec - newavail)
        avail = newavail
        R.remove(pi)
        C.remove(pj)
    return sorted(exps), avail


def laurent_to_series_mat(P, xi, prec=24, base_subs=None):
    return [[poly_series_exact(p, xi, prec, base_subs=base_subs) for p in row] for row in P]


def toeplitz_block(series_mat, r):
    """Build the r x r lower-triangular block Toeplitz matrix T_r(D) over SymPy exact field."""
    m = len(series_mat)
    n = len(series_mat[0]) if m else 0
    T = sp.zeros(r * m, r * n)
    for row_blk in range(r):
        for col_blk in range(row_blk + 1):
            deg = row_blk - col_blk
            for i in range(m):
                for j in range(n):
                    val = series_mat[i][j][deg]
                    if val != 0:
                        T[row_blk * m + i, col_blk * n + j] = sp.Rational(val.numerator, val.denominator) \
                            if isinstance(val, Fraction) else val
    return T


def bockstein_ranks(series_complex, max_page):
    """Independently compute Z^r_k, B^r_k, E^r_k dimensions and rank(d^r: E^r_{k+1}->E^r_k)
    via the exact Toeplitz linear-algebra characterization (without calling Smith normal form).
    series_complex is [S_1, S_2, ..., S_top] where S_j : C_j -> C_{j-1}."""
    dims_C = [len(series_complex[0])] + [len(S[0]) for S in series_complex]
    top_deg = len(series_complex)

    def dim_Z(k, r):
        if k == 0:
            return dims_C[0]
        T = toeplitz_block(series_complex[k - 1], r)
        n = dims_C[k]
        null_full = T.shape[1] - T.rank()
        if r == 1:
            return null_full
        T_tail = T[:, n:]  # x_0 = 0
        null_tail = T_tail.shape[1] - T_tail.rank()
        return null_full - null_tail

    def dim_B(k, r):
        if k == top_deg:
            return 0
        T = toeplitz_block(series_complex[k], r)
        m = dims_C[k]
        if r == 1:
            return T.rank()
        return T.rank() - T[:(r - 1) * m, :].rank()

    Z = {(k, r): dim_Z(k, r) for k in range(top_deg + 1) for r in range(1, max_page + 2)}
    B = {(k, r): dim_B(k, r) for k in range(top_deg + 1) for r in range(1, max_page + 2)}
    E = {(k, r): Z[(k, r)] - B[(k, r)] for k in range(top_deg + 1) for r in range(1, max_page + 2)}
    d_ranks_from_Z = {}
    for k in range(top_deg):
        for r in range(1, max_page + 1):
            rz = Z[(k + 1, r)] - Z[(k + 1, r + 1)]
            rb = B[(k, r + 1)] - B[(k, r)]
            assert rz == rb, f"Mismatch at k={k}, r={r}: Z-diff={rz}, B-diff={rb}"
            d_ranks_from_Z[(k, r)] = rz
    return E, d_ranks_from_Z


def verify_dictionary(name, P_complex, xi, max_page=5, prec=24, base_subs=None):
    """Cross-check K[[eps]] SNF elementary divisors against Toeplitz Bockstein d^r ranks."""
    S_complex = [laurent_to_series_mat(P, xi, prec=prec, base_subs=base_subs) for P in P_complex]
    snf_list = []
    for S in S_complex:
        exps, avail = smith_exponents_series(S, prec)
        assert avail > 4, f"Series precision exhausted in {name}"
        snf_list.append(exps)
    E, d_ranks = bockstein_ranks(S_complex, max_page)
    ok = True
    for k, exps in enumerate(snf_list):
        for r in range(1, max_page + 1):
            mult = sum(1 for e in exps if e == r)
            if mult != d_ranks[(k, r)]:
                ok = False
    return ok, snf_list, E, d_ranks


# --------------------------------------------------------------------------- 1. Borromean rings

def free_reduce(w):
    out = []
    for g, e in w:
        if out and out[-1][0] == g and out[-1][1] == -e:
            out.pop()
        else:
            out.append((g, e))
    return out


def finv(w):
    return [(g, -e) for g, e in reversed(w)]


def apply_aut(images, w):
    out = []
    for g, e in w:
        out += images[g] if e == 1 else finv(images[g])
    return free_reduce(out)


def artin(i, eps, n):
    x = [f"x{j}" for j in range(n)]
    im = {g: [(g, 1)] for g in x}
    if eps == 1:
        im[x[i]] = [(x[i], 1), (x[i + 1], 1), (x[i], -1)]
        im[x[i + 1]] = [(x[i], 1)]
    else:
        im[x[i]] = [(x[i + 1], 1)]
        im[x[i + 1]] = [(x[i + 1], -1), (x[i], 1), (x[i + 1], 1)]
    return im


def borromean():
    n = 3
    gens = [f"x{j}" for j in range(n)]
    images = {g: [(g, 1)] for g in gens}
    for i, eps in [(0, 1), (1, -1)] * 3:
        step = artin(i, eps, n)
        images = {g: apply_aut(step, images[g]) for g in gens}
    rels = [free_reduce([(gens[i], -1)] + images[gens[i]]) for i in range(n - 1)]
    return dict(gens=gens, rels=rels, marks=unit_marks(gens, 3), d=3)


def is_monomial_unit_ratio(expr, vars_list):
    """Check whether expr is +-1 times a Laurent monomial in vars_list."""
    if expr == 0:
        return False
    num, den = sp.fraction(sp.cancel(expr))
    pnum = sp.Poly(sp.expand(num), *vars_list)
    pden = sp.Poly(sp.expand(den), *vars_list)
    return len(pnum.terms()) == 1 and len(pden.terms()) == 1 and abs(pnum.LC()) == 1 and abs(pden.LC()) == 1


def block_borromean():
    print("\n== 1. Borromean rings: minors, generic vs coordinate vs axis-plane rays ==")
    BORR = borromean()
    D1, D2 = presentation_complex(BORR["gens"], BORR["rels"], BORR["marks"], BORR["d"])
    check("Borromean: D1 D2 = 0 in Z[Z^3]", chain_ok(D1, D2))

    # Exact 2x2 minors check: each minor equals (t_j - 1)(t1 - 1)(t2 - 1)(t3 - 1) up to monomial units
    t1, t2, t3 = sp.symbols("t1 t2 t3", nonzero=True)
    ts = [t1, t2, t3]
    to_sym = lambda p: sum(c * t1 ** g[0] * t2 ** g[1] * t3 ** g[2] for g, c in p.items()) if p else sp.Integer(0)
    M2 = sp.Matrix([[to_sym(p) for p in row] for row in D2])
    ok_minors = True
    for j in range(3):
        rows = [i for i in range(3) if i != j]
        minor = M2.extract(rows, [0, 1]).det()
        target = (ts[j] - 1) * (t1 - 1) * (t2 - 1) * (t3 - 1)
        if not is_monomial_unit_ratio(minor / target, ts):
            ok_minors = False
    check("Borromean: 2x2 minors equal (t_j-1)(t1-1)(t2-1)(t3-1) up to monomial units (so D_1 supseteq U {y_i=0})",
          ok_minors)

    # Generic ray: rho_xi = 2 = rho_2
    ok_gen, snf_gen, E_gen, _ = verify_dictionary("Borromean generic", [D1, D2], (1, 2, 3), max_page=4)
    slope_gen = numeric_slope(D2, (1, 2, 3), 2)
    check("Borromean generic ray (1,2,3): SNF=[2,2], rho_xi=2=rho_2, d^2_{2->1}=2, slope=2",
          ok_gen and snf_gen == [[1], [2, 2]] and E_gen[(1, 4)] == 0 and abs(slope_gen - 2.0) < 0.02,
          f"snf={snf_gen}, E_infty(1)={E_gen[(1,4)]}, slope={slope_gen:.4f}")

    # Coordinate rays: (1,0,0), (0,1,0), (0,0,1)
    for xi in [(1, 0, 0), (0, 1, 0), (0, 0, 1)]:
        ok_c, snf_c, E_c, dr_c = verify_dictionary(f"Borromean coord {xi}", [D1, D2], xi, max_page=4)
        M_num = mat_spec(D2, 0.0123 * np.asarray(xi, float))
        r_num = np.linalg.matrix_rank(M_num, tol=1e-10)
        check(f"Borromean coordinate ray {xi}: dictionary holds, rho_xi={len(snf_c[1])} < rho_2=2, SNF={snf_c[1]}, beta_1^ray={E_c[(1,4)]}",
              ok_c and len(snf_c[1]) == 0 and r_num == 0 and E_c[(1, 4)] == 2,
              f"snf={snf_c}, d_ranks_2->1={[dr_c[(1,r)] for r in range(1,5)]}")

    # Axis-plane rays: (1,1,0), (1,0,1), (0,1,1)
    for xi in [(1, 1, 0), (1, 0, 1), (0, 1, 1)]:
        ok_p, snf_p, E_p, dr_p = verify_dictionary(f"Borromean plane {xi}", [D1, D2], xi, max_page=4)
        r_num = np.linalg.matrix_rank(mat_spec(D2, 0.0123 * np.asarray(xi, float)), tol=1e-10)
        slope_p = numeric_slope(D2, xi, len(snf_p[1]))
        check(f"Borromean axis-plane ray {xi}: dictionary holds, rho_xi={len(snf_p[1])} < 2, SNF={snf_p[1]}, slope={slope_p:.3f}",
              ok_p and snf_p[1] == [2] and r_num == 1 and E_p[(1, 4)] == 1 and abs(slope_p - 2.0) < 0.03,
              f"snf={snf_p}, beta_1^ray={E_p[(1,4)]}, d^r_2->1={[dr_p[(1,r)] for r in range(1,5)]}")


# --------------------------------------------------------------------------- 2. Whitehead link

def whitehead_link():
    """2-bridge presentation b(8, 3) of the Whitehead link:
    <a, b | [a, w]>, w = b a b^-1 a^-1 b^-1 a b."""
    w = parse_word("b a B A B a b")
    rel = parse_word("a") + w + parse_word("A") + finv(w)
    return dict(gens=["a", "b"], rels=[rel], marks=unit_marks(["a", "b"], 2), d=2, w=w)


def magnus_expand(word, gens, deg=4):
    """Magnus expansion in Z[[X_1, ..., X_r]] as dict {tuple_of_var_indices: int coeff}."""
    def mul(A, B):
        out = {}
        for k1, c1 in A.items():
            for k2, c2 in B.items():
                if len(k1) + len(k2) <= deg:
                    k = k1 + k2
                    out[k] = out.get(k, 0) + c1 * c2
                    if out[k] == 0:
                        del out[k]
        return out

    idx = {g: i for i, g in enumerate(gens)}
    gen_p = [{(): 1, (i,): 1} for i in range(len(gens))]
    gen_m = [{k: (-1) ** n for n in range(deg + 1) for k in [(i,) * n]} for i in range(len(gens))]
    cur = {(): 1}
    for g, e in word:
        cur = mul(cur, gen_p[idx[g]] if e == 1 else gen_m[idx[g]])
    return cur


def block_whitehead():
    print("\n== 2. Whitehead link (2-bridge b(8,3), 4-fold Milnor invariant) ==")
    WH = whitehead_link()
    D1, D2 = presentation_complex(WH["gens"], WH["rels"], WH["marks"], WH["d"])
    check("Whitehead: D1 D2 = 0 in Z[Z^2]", chain_ok(D1, D2))

    t1, t2 = sp.symbols("t1 t2", nonzero=True)
    to_sym = lambda p: sum(c * t1 ** g[0] * t2 ** g[1] for g, c in p.items()) if p else sp.Integer(0)
    da = sp.factor(to_sym(D2[0][0]))
    db = sp.factor(to_sym(D2[1][0]))
    ok_alex = (sp.simplify(da - (t1 - 1) * (t2 - 1) ** 2 / t2) == 0
               and sp.simplify(db + (t1 - 1) ** 2 * (t2 - 1) / t2) == 0)
    check("Whitehead: exact Fox vector = t2^-1 * ((t1-1)(t2-1)^2, -(t1-1)^2(t2-1)), gcd=(t1-1)(t2-1)",
          ok_alex, f"D2 = [{da}, {db}]^T")

    mag_R = magnus_expand(WH["rels"][0], ["a", "b"], deg=4)
    mag_lam = magnus_expand(WH["w"] + parse_word("A"), ["a", "b"], deg=3)
    deg_R = {d: {k: v for k, v in mag_R.items() if len(k) == d} for d in range(1, 5)}
    deg_lam = {d: {k: v for k, v in mag_lam.items() if len(k) == d} for d in range(1, 4)}
    check("Whitehead Magnus: relator R=[a,w] has zero deg 1,2,3 terms and nonzero deg 4 (4-fold Milnor invariant)",
          not deg_R[1] and not deg_R[2] and not deg_R[3] and len(deg_R[4]) > 0
          and not deg_lam[1] and not deg_lam[2] and deg_lam[3].get((0, 1, 1), 0) != 0,
          f"lam_a deg3={deg_lam[3]}, R deg4 nonzero count={len(deg_R[4])}")

    for xi in [(1, 1), (1, 2), (2, -3)]:
        ok_w, snf_w, E_w, dr_w = verify_dictionary(f"Whitehead {xi}", [D1, D2], xi, max_page=5)
        sl = numeric_slope(D2, xi, 1)
        check(f"Whitehead generic ray {xi}: SNF=[3], d^1=0, d^2=0, d^3=1 (4-fold Milnor), slope=3",
              ok_w and snf_w == [[1], [3]] and dr_w[(1, 1)] == 0 and dr_w[(1, 2)] == 0
              and dr_w[(1, 3)] == 1 and E_w[(1, 4)] == 0 and abs(sl - 3.0) < 0.02,
              f"snf={snf_w}, d^r_2->1={[dr_w[(1,r)] for r in range(1,5)]}, slope={sl:.4f}")

    for xi in [(1, 0), (0, 1)]:
        ok_c, snf_c, E_c, dr_c = verify_dictionary(f"Whitehead coord {xi}", [D1, D2], xi, max_page=5)
        check(f"Whitehead coordinate ray {xi}: rank drop rho_xi=0 < 1, SNF=[], beta_1^ray=1",
              ok_c and snf_c == [[1], []] and E_c[(1, 5)] == 1 and all(dr_c[(1, r)] == 0 for r in range(1, 5)),
              f"snf={snf_c}, E_infty(1)={E_c[(1,5)]}")


# --------------------------------------------------------------------------- 3. 4-step filiform nilmanifold

def filiform4_complex():
    """5-dim 4-step filiform nilpotent presentation complex X_{fil,4}^(2)."""
    gens = ["a", "b", "c", "d", "e"]
    rels = [
        parse_word("a b A B C"),
        parse_word("a c A C D"),
        parse_word("a d A D E"),
        parse_word("a e A E"),
        parse_word("b c B C"),
        parse_word("b d B D"),
        parse_word("b e B E"),
        parse_word("c d C D"),
        parse_word("c e C E"),
        parse_word("d e D E"),
    ]
    return dict(gens=gens, rels=rels, marks=unit_marks(["a", "b"], 2, zero=["c", "d", "e"]), d=2)


def chevalley_eilenberg_filiform4(xi, prec=10):
    """Exact Farber complex (Lambda^bullet f_4^* [[t]], d_CE + t omega_xi wedge) for closed 5-manifold M_5."""
    bases = [list(itertools.combinations(range(5), k)) for k in range(6)]
    idx = [{B: i for i, B in enumerate(bases[k])} for k in range(6)]
    d1 = {0: [], 1: [], 2: [(-1, (0, 1))], 3: [(-1, (0, 2))], 4: [(-1, (0, 3))]}

    def wedge_left(a, tup):
        if a in tup:
            return None
        pos = sum(1 for x in tup if x < a)
        return (-1) ** pos, tuple(sorted(list(tup) + [a]))

    mats = []
    for k in range(5):
        rows, cols = len(bases[k + 1]), len(bases[k])
        M = [[[Fraction(0)] * prec for _ in range(cols)] for _ in range(rows)]
        for c, I in enumerate(bases[k]):
            for p, a in enumerate(I):
                rest = I[:p] + I[p + 1:]
                for coeff, pair in d1[a]:
                    w1 = wedge_left(pair[1], rest)
                    if w1 is None:
                        continue
                    s1, t1 = w1
                    w2 = wedge_left(pair[0], t1)
                    if w2 is None:
                        continue
                    s2, t2 = w2
                    r = idx[k + 1][t2]
                    M[r][c][0] += Fraction((-1) ** p * coeff * s1 * s2)
            for g in (0, 1):
                if xi[g] == 0:
                    continue
                wg = wedge_left(g, I)
                if wg is not None:
                    sg, tg = wg
                    r = idx[k + 1][tg]
                    M[r][c][1] += Fraction(xi[g] * sg)
        mats.append(M)
    return bases, mats


def transpose_series_mat(M):
    rows, cols = len(M), len(M[0])
    return [[list(M[r][c]) for r in range(rows)] for c in range(cols)]


def check_series_chain(mats):
    """Verify M_{k+1} * M_k == 0 in Q[[t]] up to prec."""
    prec = len(mats[0][0][0])
    for k in range(len(mats) - 1):
        A, B = mats[k + 1], mats[k]
        m, n, p = len(A), len(B), len(B[0])
        for i in range(m):
            for j in range(p):
                for deg in range(prec):
                    s = sum(A[i][r][d] * B[r][j][deg - d] for r in range(n) for d in range(deg + 1))
                    if s != 0:
                        return False
    return True


def block_filiform4():
    print("\n== 3. 4-step filiform nilpotent presentation X_{fil,4}^(2) & closed 5-manifold M_5 ==")
    FIL4 = filiform4_complex()
    D1, D2 = presentation_complex(FIL4["gens"], FIL4["rels"], FIL4["marks"], FIL4["d"])
    check("Filiform-4: D1 D2 = 0 in Z[Z^2]", chain_ok(D1, D2))

    cases = [((1, 0), [0, 0, 0, 4], 4), ((0, 1), [0, 0, 0, 2], 2),
             ((1, 1), [0, 0, 0, 2], 2), ((2, 3), [0, 0, 0, 2], 2)]
    for xi, want, r_want in cases:
        ok_f, snf_f, E_f, dr_f = verify_dictionary(f"Filiform-4 {xi}", [D1, D2], xi, max_page=6, prec=28)
        sl = numeric_slope(D2, xi, 4)
        check(f"Filiform-4 2-complex ray {xi}: SNF={want}, d^{r_want}_{{2->1}}=1, slope={r_want}",
              ok_f and snf_f == [[1], want] and dr_f[(1, r_want)] == 1 and abs(sl - r_want) < 0.04,
              f"snf={snf_f}, d^r_2->1={[dr_f[(1,r)] for r in range(1,6)]}, slope={sl:.4f}")

    for xi, want_deg1_pos in [((1, 0), [4]), ((0, 1), [2]), ((1, 1), [2])]:
        _, mats = chevalley_eilenberg_filiform4(xi, prec=12)
        assert check_series_chain(mats), f"CE Farber complex does not square to zero for {xi}"
        snfs = [smith_exponents_series(M, 12)[0] for M in mats]
        pos_snfs = [[e for e in ex if e >= 1] for ex in snfs]
        dual_chain = [transpose_series_mat(M) for M in mats]
        E_dual, dr_dual = bockstein_ranks(dual_chain, 5)
        ok_dict = all(sum(1 for e in snfs[k] if e == r) == dr_dual[(k, r)]
                      for k in range(5) for r in range(1, 6))
        E_1_coh = [E_dual[(k, 1)] for k in range(6)]
        E_inf_coh = [E_dual[(k, 6)] for k in range(6)]
        check(f"Filiform-4 closed 5-manifold CE Farber {xi}: deg 1->2 positive SNF={want_deg1_pos}, all degrees match",
              ok_dict and pos_snfs[1] == want_deg1_pos,
              f"pos_SNF(k=0..4)={pos_snfs}, E_1={E_1_coh}, E_inf={E_inf_coh}")


# --------------------------------------------------------------------------- 4. Heisenberg vee T^2

def heis_vee_t2(shared_z2=False):
    gens = ["a", "b", "c", "u", "v"]
    rels = [
        parse_word("a b A B C"),
        parse_word("a c A C"),
        parse_word("b c B C"),
        parse_word("u v U V"),
    ]
    if shared_z2:
        marks = {
            "a": np.array([1, 0]), "b": np.array([0, 1]), "c": np.array([0, 0]),
            "u": np.array([1, 0]), "v": np.array([0, 1]),
        }
        d = 2
    else:
        marks = unit_marks(["a", "b", "u", "v"], 4, zero=["c"])
        d = 4
    return dict(gens=gens, rels=rels, marks=marks, d=d)


def block_heis_vee_t2():
    print("\n== 4. Heisenberg vee T^2 (direct-sum additivity, mixed [0, 1, 2], rank drops) ==")
    HV4 = heis_vee_t2(shared_z2=False)
    D1, D2 = presentation_complex(HV4["gens"], HV4["rels"], HV4["marks"], HV4["d"])
    check("Heis vee T^2 (Z^4): D1 D2 = 0 in Z[Z^4]", chain_ok(D1, D2))

    for xi in [(1, 1, 1, 1), (1, 2, -1, 3)]:
        ok_m, snf_m, E_m, dr_m = verify_dictionary(f"Heis v T^2 {xi}", [D1, D2], xi, max_page=5)
        sl = numeric_slope(D2, xi, 3)
        check(f"Heis v T^2 ray {xi}: mixed SNF=[0,1,2], d^1=1, d^2=1, beta_1^ray=1, slope=2",
              ok_m and snf_m == [[1], [0, 1, 2]] and dr_m[(1, 1)] == 1 and dr_m[(1, 2)] == 1
              and E_m[(1, 4)] == 1 and abs(sl - 2.0) < 0.02,
              f"snf={snf_m}, d^r_2->1={[dr_m[(1,r)] for r in range(1,4)]}, slope={sl:.4f}")

    ok_h, snf_h, _, _ = verify_dictionary("Heis-only ray", [D1, D2], (1, 2, 0, 0), max_page=4)
    ok_t, snf_t, _, _ = verify_dictionary("T^2-only ray", [D1, D2], (0, 0, 1, 2), max_page=4)
    check("Heis v T^2 (Z^4) sub-torus rank drops: (1,2,0,0)->[0,2] (rho=2<3), (0,0,1,2)->[0,1] (rho=2<3)",
          ok_h and snf_h[1] == [0, 2] and ok_t and snf_t[1] == [0, 1],
          f"Heis-only={snf_h[1]}, T2-only={snf_t[1]}")

    HV2 = heis_vee_t2(shared_z2=True)
    D1_2, D2_2 = presentation_complex(HV2["gens"], HV2["rels"], HV2["marks"], 2)
    ok_s, snf_s, E_s, dr_s = verify_dictionary("Heis v T^2 shared Z^2", [D1_2, D2_2], (1, 2), max_page=4)
    check("Heis v T^2 (shared Z^2): SNF=[0,1,2], d^1=1, d^2=1, beta_1^ray=1",
          ok_s and snf_s == [[1], [0, 1, 2]] and dr_s[(1, 1)] == 1 and dr_s[(1, 2)] == 1 and E_s[(1, 4)] == 1)


# --------------------------------------------------------------------------- 5. Extensions

def cover_complex_matrices(D1, D2, N):
    """Build exact integer boundary matrices of the (Z/N)^1 cyclic cover of a Z^1-marked complex."""
    n1 = len(D1[0])
    n2 = len(D2[0])
    M1 = sp.zeros(N, n1 * N)
    M2 = sp.zeros(n1 * N, n2 * N)
    for j in range(n1):
        for (h,), c in D1[0][j].items():
            for g in range(N):
                M1[(g + h) % N, j * N + g] += c
    for i in range(n1):
        for j in range(n2):
            for (h,), c in D2[i][j].items():
                for g in range(N):
                    M2[i * N + (g + h) % N, j * N + g] += c
    return M1, M2


def block_extensions():
    print("\n== 5. Extensions: torsion-point non-formality & higher-degree non-formality ==")
    # Extension A: Knot 8_20 (3-braid closure of s1^3 s2^-1 s1^-3 s2^-1)
    n = 3
    gens = ["x0", "x1", "x2"]
    images = {g: [(g, 1)] for g in gens}
    braid = [(0, 1)] * 3 + [(1, -1)] + [(0, -1)] * 3 + [(1, -1)]
    for i, eps in braid:
        step = artin(i, eps, n)
        images = {g: apply_aut(step, images[g]) for g in gens}
    rels = [free_reduce([(gens[i], -1)] + images[gens[i]]) for i in range(n - 1)]
    marks_z1 = {g: np.array([1]) for g in gens}
    D1, D2 = presentation_complex(gens, rels, marks_z1, 1)
    check("Knot 8_20 (3-braid): D1 D2 = 0 in Z[Z^1]", chain_ok(D1, D2))

    t = sp.symbols("t", nonzero=True)
    to_sym1 = lambda p: sum(c * t ** g[0] for g, c in p.items()) if p else sp.Integer(0)
    Msym = sp.Matrix([[to_sym1(p) for p in row] for row in D2])
    minors = [sp.factor(Msym.extract([i for i in range(3) if i != j], [0, 1]).det()) for j in range(3)]
    entries_poly = [sp.Poly(sp.expand(t ** 10 * e), t) for e in Msym if e != 0]
    gcd1 = entries_poly[0]
    for e in entries_poly[1:]:
        gcd1 = sp.gcd(gcd1, e)
    gcd1_expr = gcd1.as_expr()
    while gcd1_expr.subs(t, 0) == 0:
        gcd1_expr = sp.simplify(gcd1_expr / t)
    minor_polys = [sp.Poly(sp.expand(t ** 20 * m), t) for m in minors if m != 0]
    gcd2 = minor_polys[0]
    for m in minor_polys[1:]:
        gcd2 = sp.gcd(gcd2, m)
    gcd2_expr = gcd2.as_expr()
    while gcd2_expr.subs(t, 0) == 0:
        gcd2_expr = sp.simplify(gcd2_expr / t)
    want_alex = (t ** 2 - t + 1) ** 2
    check("Knot 8_20: Alexander module is cyclic Q[t,t^-1]/(t^2-t+1)^2 (1x1 gcd=1, 2x2 gcd=(t^2-t+1)^2)",
          sp.simplify(gcd1_expr) in (1, -1) and sp.simplify(gcd2_expr / want_alex) in (1, -1),
          f"gcd1={gcd1_expr}, gcd2={sp.factor(gcd2_expr)}")

    ok0, snf0, E0, _ = verify_dictionary("8_20 at y0=0", [D1, D2], (1,), max_page=4, prec=16)
    check("Knot 8_20 at y0=0: SNF=[0,0], r_1(1; 0) = 0, beta_1^ray=0 (pi_1 is 1-formal)",
          ok0 and snf0 == [[1], [0, 0]] and E0[(1, 4)] == 0)

    zeta6 = (sp.Integer(1) + sp.I * sp.sqrt(3)) / 2
    ok6, snf6, _, dr6 = verify_dictionary("8_20 at y0=1/6", [D1, D2], (1,), max_page=4, prec=16, base_subs=[zeta6])
    sl6 = numeric_slope(D2, (1.0,), 2, y0=np.array([1.0 / 6.0]))
    check("Knot 8_20 at y0=1/6: exact Q(zeta6)[[eps]] SNF=[0, 2], r_1(1; 1/6)=2, d^2_{2->1}=1, slope=2",
          ok6 and snf6 == [[0], [0, 2]] and dr6[(1, 2)] == 1 and abs(sl6 - 2.0) < 0.02,
          f"snf={snf6}, d^r_2->1={[dr6[(1,r)] for r in range(1,4)]}, slope={sl6:.4f}")

    def lift_to_cover(D, N):
        rows, cols = len(D), len(D[0])
        out = [[{} for _ in range(cols * N)] for _ in range(rows * N)]
        for i in range(rows):
            for j in range(cols):
                for (h,), c in D[i][j].items():
                    for g in range(N):
                        q_shift, rem = divmod(g + h, N)
                        r_idx = i * N + rem
                        c_idx = j * N + g
                        out[r_idx][c_idx] = padd(out[r_idx][c_idx], {(q_shift,): c})
        return out

    D1_cov = lift_to_cover(D1, 6)
    D2_cov = lift_to_cover(D2, 6)
    check("Knot 8_20 6-fold cover X_6: D1_cov D2_cov = 0 in Z[Z^1]", chain_ok(D1_cov, D2_cov))
    M1_int, M2_int = cover_complex_matrices(D1, D2, 6)
    check("Knot 8_20 6-fold cover X_6: connected (rank D1_cov(0) = 5), H_1(X_6;Q) = Q^3",
          M1_int.rank() == 5 and (3 * 6 - M1_int.rank() - M2_int.rank()) == 3,
          f"rank D1={M1_int.rank()}, rank D2={M2_int.rank()}, b1(X_6)={18 - M1_int.rank() - M2_int.rank()}")
    ok_cov, snf_cov, E_cov, dr_cov = verify_dictionary("8_20 X_6 at y0=0", [D1_cov, D2_cov], (1,), max_page=4, prec=14)
    check("Knot 8_20 6-fold cover X_6 at y0=0: SNF=[0]*10+[2,2], d^2_{2->1}=2, b_ray=0 -> pi_1(X_6) not 1-formal",
          ok_cov and snf_cov[1] == [0] * 10 + [2, 2] and dr_cov[(1, 2)] == 2 and E_cov[(1, 4)] == 0,
          f"snf[1]={snf_cov[1]}, d^r_2->1={[dr_cov[(1,r)] for r in range(1,4)]}")

    F_div6, F_coprime6 = [], []
    for N in range(5, 31):
        _, M2N = cover_complex_matrices(D1, D2, N)
        s = np.linalg.svd(np.array(M2N.tolist(), dtype=float), compute_uv=False)
        spos = s[s > 1e-10]
        fill = 1.0 / float(np.min(spos))
        if N % 6 == 0:
            F_div6.append((N, fill))
        elif math.gcd(N, 6) == 1:
            F_coprime6.append((N, fill))
    ratios_6 = [f / (N ** 2) for N, f in F_div6]
    ratios_cop = [f / (N ** 2) for N, f in F_coprime6]
    check("Knot 8_20 congruence tower: Fill_1(X_N) = Theta(N^2) on both 6|N and gcd(6,N)=1 (N=5..30)",
          min(ratios_6) > 0.005 and max(ratios_6) < 0.05 and min(ratios_cop) > 0.15 and max(ratios_cop) < 0.5,
          f"6|N F/N^2={[round(x,5) for x in ratios_6]}, gcd(6,N)=1 F/N^2={[round(x,4) for x in ratios_cop]}")

    # Extension B: Higher-degree non-formality (T^2 vee S^3) U e^4_{(t1 - 1)^2}
    D1_T = [[{(1, 0): 1, (0, 0): -1}, {(0, 1): 1, (0, 0): -1}]]
    D2_T = [[{(0, 1): -1, (0, 0): 1}], [{(1, 0): 1, (0, 0): -1}]]
    D3_T = [[{}]]
    D4_X = [[{(2, 0): 1, (1, 0): -2, (0, 0): 1}]]
    for xi in [(1, 1), (1, 0)]:
        ok_hd, snf_hd, _, dr_hd = verify_dictionary(f"Higher-deg (T^2 v S^3) U e^4 {xi}",
                                                   [D1_T, D2_T, D3_T, D4_X], xi, max_page=4)
        check(f"Higher-degree non-formality (T^2 v S^3) U e^4_{{(t1-1)^2}} ray {xi}: r_1=1, yet r_3=2 and d^2_{{4->3}}=1",
              ok_hd and snf_hd == [[1], [1], [], [2]] and dr_hd[(3, 1)] == 0 and dr_hd[(3, 2)] == 1,
              f"snf={snf_hd}, d^r_4->3={[dr_hd[(3,r)] for r in range(1,4)]}")


def main():
    block_borromean()
    block_whitehead()
    block_filiform4()
    block_heis_vee_t2()
    block_extensions()
    total = RESULTS["pass"] + len(RESULTS["fail"])
    print(f"\n{RESULTS['pass']}/{total} checks passed.")
    if RESULTS["fail"]:
        print("FAILED: " + "; ".join(RESULTS["fail"]))
        sys.exit(1)


if __name__ == "__main__":
    main()
