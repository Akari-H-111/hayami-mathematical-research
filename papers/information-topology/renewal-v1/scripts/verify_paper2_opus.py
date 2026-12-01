#!/usr/bin/env python3
"""Verifier for the Paper II sections in sections/p2_opus_nonformality.tex.

Run from any directory with
    ~/mamba/envs/arithscope/bin/python -B verify_paper2_opus.py
Do not use -O. The script exits with status 0 only if every check passes.

Conventions match the paper. A presentation complex has one 0-cell, one 1-cell per
generator and one 2-cell per relator. Its differentials over Lambda = Z[Z^d] come from
Fox calculus. A Laurent polynomial sum c_g t^g is specialized at y in T^d to
sum c_g exp(2 pi i <g, y>).

Blocks:
  A  Koszul identity Delta_k = b_1(y)^2 Id for the product torus, d = 2, 3, 4 (exact + numeric).
  B  Heisenberg presentation complex: exact Gram trace, 2x2 minor sum, determinant,
     eigenvalues and the bounds s^4/17 <= lambda_- <= s^4 (exact), plus numeric SVD checks.
  C  Ray exponents from the Smith form over the local ring at t = 0 (exact series
     elimination over Q), cross-checked by numeric log-log slopes: torus, Heisenberg,
     genus-2 surface, 5-dimensional Heisenberg, Borromean rings (Artin presentation),
     and the curved family X_m at a point of the curve.
  D  Finite congruence covers X_N, N = 2..20: integer boundary matrices of the actual
     covers, smallest positive singular value against the closed forms, growth N^2 vs N.
  E  Aomoto and Hodge Schur complement on the 2-torus and Heisenberg (with the raw
     derivative form as a negative control), harmonic cap maps, depth count, and the
     chain-level cap identity on an ordered simplicial torus.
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

RNG = np.random.default_rng(20261201)
TWO_PI_I = 2j * math.pi
RESULTS = {"pass": 0, "fail": []}


def check(name, ok, detail=""):
    ok = bool(ok)
    print(("PASS " if ok else "FAIL ") + name + (f"  [{detail}]" if detail else ""))
    if ok:
        RESULTS["pass"] += 1
    else:
        RESULTS["fail"].append(name)


# --------------------------------------------------------------------------- Laurent polynomials
# A Laurent polynomial over Z^d is a dict {exponent tuple: integer coefficient}.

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


def pderiv(p, xi):
    """d/dt at t = 0 of p(t xi)."""
    return sum(c * TWO_PI_I * np.dot(g, xi) for g, c in p.items()) if p else 0.0


def mat_spec(P, y):
    return np.array([[pspec(p, y) for p in row] for row in P], dtype=complex)


def mat_deriv(P, xi):
    return np.array([[pderiv(p, xi) for p in row] for row in P], dtype=complex)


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


# --------------------------------------------------------------------------- Fox calculus

def parse_word(s):
    """'a b A B C' -> [('a',1),('b',1),('a',-1),('b',-1),('c',-1)]."""
    return [(ch.lower(), 1 if ch.islower() else -1) for ch in s.split()]


def fox(word, x, marks, d):
    """Fox derivative d word / d x, pushed to Z[Z^d] along the marking."""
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
    """Return (D1, D2) as matrices of Laurent polynomials.
    D1 is 1 x n1 (entry x - 1); D2 is n1 x n2 (column j = Fox vector of relator j)."""
    zero = tuple([0] * d)
    D1 = [[padd({tuple(int(v) for v in marks[g]): 1}, {zero: 1}, -1) for g in gens]]
    D2 = [[fox(r, g, marks, d) for r in relators] for g in gens]
    return D1, D2


def abelian_image(word, marks, d):
    v = np.zeros(d, dtype=int)
    for g, e in word:
        v = v + e * marks[g]
    return v


def chain_ok(D1, D2):
    prod = mat_mul_poly(D1, D2)
    return all(not p for row in prod for p in row)


def unit_marks(names, d, zero=()):
    marks = {}
    for i, g in enumerate(names):
        v = np.zeros(d, dtype=int)
        v[i] = 1
        marks[g] = v
    for g in zero:
        marks[g] = np.zeros(d, dtype=int)
    return marks


def sv(A):
    return np.linalg.svd(A, compute_uv=False)


def smallest_positive_sv(A, rank):
    s = np.sort(sv(A))[::-1]
    return s[rank - 1], (s[rank] if rank < len(s) else 0.0)


def chord(y):
    return float(np.linalg.norm(np.exp(TWO_PI_I * np.asarray(y)) - 1))


# --------------------------------------------------------------------------- example complexes
HEIS = dict(gens=["a", "b", "c"],
            rels=[parse_word("a b A B C"), parse_word("a c A C"), parse_word("b c B C")],
            marks=unit_marks(["a", "b"], 2, zero=["c"]), d=2)
TORUS2 = dict(gens=["a", "b"], rels=[parse_word("a b A B")], marks=unit_marks(["a", "b"], 2), d=2)
SURF2 = dict(gens=["a", "b", "e", "f"], rels=[parse_word("a b A B e f E F")],
             marks=unit_marks(["a", "b", "e", "f"], 4), d=4)
HEIS5 = dict(gens=["a", "b", "e", "f", "z"],
             rels=[parse_word(w) for w in ["a b A B Z", "e f E F Z", "a e A E", "a f A F", "b e B E",
                                           "b f B F", "a z A Z", "b z B Z", "e z E Z", "f z F Z"]],
             marks=unit_marks(["a", "b", "e", "f"], 4, zero=["z"]), d=4)


def build(ex):
    return presentation_complex(ex["gens"], ex["rels"], ex["marks"], ex["d"])


# ---------------- Borromean rings: Artin presentation of the closure of (s1 s2^-1)^3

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
    return dict(gens=gens, rels=rels, marks=unit_marks(gens, 3), d=3, images=images)


BORR = borromean()


# =========================================================================== Block A: Koszul

def koszul_block():
    print("\n== A. Koszul identity on the product torus ==")
    for d in (2, 3, 4):
        w = sp.symbols(f"w1:{d + 1}")
        wb = sp.symbols(f"wb1:{d + 1}")
        bases = [list(itertools.combinations(range(d), k)) for k in range(d + 1)]

        def Dk(k, sym):
            # cube faces: boundary of e_I is sum_p (-1)^p (t_{I[p]} - 1) e_{I minus I[p]}
            M = sp.zeros(len(bases[k - 1]), len(bases[k]))
            idx = {I: r for r, I in enumerate(bases[k - 1])}
            for c, I in enumerate(bases[k]):
                for p, j in enumerate(I):
                    J = tuple(x for x in I if x != j)
                    M[idx[J], c] += (-1) ** p * sym[j]
            return M

        D = {k: Dk(k, w) for k in range(1, d + 1)}
        Dadj = {k: Dk(k, wb).T for k in range(1, d + 1)}
        norm2 = sum(a * b for a, b in zip(w, wb))
        ok_sq, ok_lap = True, True
        for k in range(0, d + 1):
            n = len(bases[k])
            lap = sp.zeros(n, n)
            if k >= 1:
                lap += Dadj[k] * D[k]
            if k + 1 <= d:
                lap += D[k + 1] * Dadj[k + 1]
            if k >= 1 and k + 1 <= d:
                ok_sq &= (D[k] * D[k + 1]).expand() == sp.zeros(len(bases[k - 1]), len(bases[k + 1]))
            ok_lap &= (lap - norm2 * sp.eye(n)).expand() == sp.zeros(n, n)
        check(f"Koszul d={d}: boundary squares to zero (exact)", ok_sq)
        check(f"Koszul d={d}: Delta_k = |w|^2 Id in every degree 0..{d} (exact)", ok_lap)
        # numeric: positive singular values of D_{k+1}(y) all equal b_1(y), count C(d-1,k)
        worst, ok_count = 0.0, True
        for _ in range(40):
            y = RNG.random(d)
            wy = np.exp(TWO_PI_I * y) - 1
            b1 = np.linalg.norm(wy)
            for k in range(0, d):
                M = np.array(D[k + 1].subs(dict(zip(w, wy))).evalf(), dtype=complex)
                s = sv(M)
                pos = s[s > 1e-9 * b1]
                ok_count &= len(pos) == math.comb(d - 1, k)
                worst = max(worst, float(np.max(np.abs(pos - b1)) / b1))
        check(f"Koszul d={d}: F_k(y) = 1/b_1(y) for 0 <= k < d, rank C(d-1,k) (NUM, 40 points)",
              ok_count and worst < 1e-12, f"max rel err {worst:.1e}")
    # the Fox presentation torus agrees with the product torus in degree 1
    D1, D2 = build(TORUS2)
    worst = 0.0
    for _ in range(40):
        y = RNG.random(2)
        worst = max(worst, abs(sv(mat_spec(D2, y))[0] - chord(y)) / chord(y))
    check("Fox torus <a,b|[a,b]>: sigma(D_2) = b_1(y) (NUM)", worst < 1e-12, f"{worst:.1e}")


# =========================================================================== Block B: Heisenberg

def heisenberg_block():
    print("\n== B. Heisenberg presentation complex ==")
    D1, D2 = build(HEIS)
    check("Heisenberg: D_1 D_2 = 0 in Z[Z^2] (Fox fundamental formula)", chain_ok(D1, D2))
    check("Heisenberg: relators abelianize to 0 under the marking",
          all(not abelian_image(r, HEIS["marks"], 2).any() for r in HEIS["rels"]))
    u, v = sp.symbols("u v", nonzero=True)

    def to_sym(p, conj=False):
        return sum(c * (u ** (-g[0] if conj else g[0])) * (v ** (-g[1] if conj else g[1]))
                   for g, c in p.items()) if p else sp.Integer(0)

    M = sp.Matrix([[to_sym(p) for p in row] for row in D2])
    Mh = sp.Matrix([[to_sym(D2[i][j], True) for i in range(3)] for j in range(3)])  # conj transpose on |u|=|v|=1
    hand = sp.Matrix([[1 - v, 0, 0], [u - 1, 0, 0], [-1, u - 1, v - 1]])
    check("Heisenberg: Fox matrix equals the closed form (columns (1-v,u-1,-1),(0,0,u-1),(0,0,v-1))",
          sp.simplify(M - hand) == sp.zeros(3, 3))
    S = sp.cancel((u - 1) * (1 / u - 1) + (v - 1) * (1 / v - 1))  # s^2 = b_1(y)^2 on the unit torus
    G = (Mh * M).applyfunc(sp.cancel)
    tr = sp.cancel(G.trace() - (1 + 2 * S))
    minors = sum(G.extract([i, j], [i, j]).det() for i, j in [(0, 1), (0, 2), (1, 2)])
    check("Heisenberg (exact): trace of Gram = 1 + 2 s^2", tr == 0)
    check("Heisenberg (exact): sum of principal 2x2 minors = s^4", sp.cancel(minors - S ** 2) == 0)
    check("Heisenberg (exact): det Gram = 0", sp.cancel(G.det()) == 0)
    lam = sp.symbols("lambda")
    Ssym = sp.symbols("S", positive=True)
    charpoly = sp.factor(sp.cancel(G.charpoly(lam).as_expr() - lam * (lam ** 2 - (1 + 2 * S) * lam + S ** 2)))
    check("Heisenberg (exact): charpoly = lambda (lambda^2 - (1+2s^2) lambda + s^4)", charpoly == 0)
    lp = ((1 + 2 * Ssym) + sp.sqrt(1 + 4 * Ssym)) / 2
    lm = ((1 + 2 * Ssym) - sp.sqrt(1 + 4 * Ssym)) / 2
    quad = lambda L: sp.expand(L ** 2 - (1 + 2 * Ssym) * L + Ssym ** 2)
    check("Heisenberg (exact): lambda_+- = ((1+2s^2) +- sqrt(1+4s^2))/2 are the roots",
          sp.simplify(quad(lp)) == 0 and sp.simplify(quad(lm)) == 0)
    check("Heisenberg (exact): lambda_+ lambda_- = s^4", sp.simplify(lp * lm - Ssym ** 2) == 0)
    # bounds on s^2 in (0, 8]: s^2 = 4 - 2cos a - 2cos b <= 8
    a, b = sp.symbols("a b", real=True)
    s2_trig = sp.simplify(((sp.exp(sp.I * a) - 1) * (sp.exp(-sp.I * a) - 1)
                           + (sp.exp(sp.I * b) - 1) * (sp.exp(-sp.I * b) - 1)).rewrite(sp.cos))
    check("Heisenberg (exact): s^2 = 4 - 2cos(a) - 2cos(b) <= 8",
          sp.simplify(s2_trig - (4 - 2 * sp.cos(a) - 2 * sp.cos(b))) == 0)
    dlp = sp.simplify(sp.diff(lp, Ssym) - (1 + 1 / sp.sqrt(1 + 4 * Ssym)))
    check("Heisenberg (exact): d lambda_+/d(s^2) = 1 + (1+4s^2)^(-1/2) > 0, so lambda_+ increases", dlp == 0)
    lp_max = sp.nsimplify(lp.subs(Ssym, 8))
    check("Heisenberg (exact): lambda_+(s^2=8) = (17+sqrt(33))/2 < 17",
          sp.simplify(lp_max - (17 + sp.sqrt(33)) / 2) == 0 and (17 + sp.sqrt(33)) / 2 < 17)
    check("Heisenberg (exact): lambda_+ - (1 + s^2) = (sqrt(1+4s^2) - 1)/2 >= 0",
          sp.simplify(lp - (1 + Ssym) - (sp.sqrt(1 + 4 * Ssym) - 1) / 2) == 0)
    # explicit exact bounds: on s^2 in [0, 8], 1 <= lambda_+ < 17, hence s^4/17 <= lambda_- = s^4/lambda_+ <= s^4
    Sr = sp.symbols("S_r", real=True)
    lpr = ((1 + 2 * Sr) + sp.sqrt(1 + 4 * Sr)) / 2
    I08 = sp.Interval(0, 8)
    no_low = sp.solveset(lpr < 1, Sr, I08) == sp.EmptySet
    no_high = sp.solveset(lpr >= 17, Sr, I08) == sp.EmptySet
    lmr = Sr ** 2 / lpr
    upper = sp.simplify(Sr ** 2 - lmr - Sr ** 2 * (lpr - 1) / lpr) == 0      # s^4 - lambda_- = s^4 (lambda_+ - 1)/lambda_+
    lower = sp.simplify(lmr - Sr ** 2 / 17 - Sr ** 2 * (17 - lpr) / (17 * lpr)) == 0
    check("Heisenberg (exact): s^4/17 <= lambda_- <= s^4 for s^2 in [0,8] "
          "(lambda_+ in [1,17) on [0,8] by solveset; difference identities)", no_low and no_high and upper and lower)
    # so lambda_- = s^4/lambda_+ lies in [s^4/17, s^4/(1+s^2)] subset [s^4/17, s^4]
    worst_cf, lo, hi = 0.0, np.inf, 0.0
    for _ in range(400):
        y = RNG.random(2)
        if RNG.random() < 0.3:
            y = y * 10.0 ** (-RNG.integers(1, 4))
        A = mat_spec(D2, y)
        s2 = chord(y) ** 2
        ev = np.sort(sv(A)) [::-1] ** 2
        lpn = ((1 + 2 * s2) + math.sqrt(1 + 4 * s2)) / 2
        lmn = s2 ** 2 / lpn
        worst_cf = max(worst_cf, abs(ev[0] - lpn) / lpn, abs(ev[1] - lmn) / lmn, math.sqrt(abs(ev[2]) / lpn))
        F1b2 = (1 / math.sqrt(ev[1])) * s2
        lo, hi = min(lo, F1b2), max(hi, F1b2)
    check("Heisenberg (NUM, 400 points): spectrum of D_2 D_2^* = {lambda_+, lambda_-, 0}", worst_cf < 1e-8,
          f"max rel err {worst_cf:.1e}")
    check("Heisenberg (NUM): 1 <= F_1 b_1^2 <= sqrt((17+sqrt 33)/2) <= sqrt(17)",
          lo >= 1 - 1e-9 and hi <= math.sqrt((17 + math.sqrt(33)) / 2) + 1e-9, f"range [{lo:.4f}, {hi:.4f}]")
    y = np.array([0.5, 0.5])
    A = mat_spec(D2, y)
    F1b2 = (1 / smallest_positive_sv(A, 2)[0]) * chord(y) ** 2
    check("Heisenberg (NUM): sharp constant attained at y = (1/2,1/2)",
          abs(F1b2 - math.sqrt((17 + math.sqrt(33)) / 2)) < 1e-12, f"{F1b2:.6f}")
    r0 = np.linalg.matrix_rank(mat_spec(D2, np.zeros(2)))
    r1 = np.linalg.matrix_rank(mat_spec(D2, np.array([0.13, 0.29])))
    check("Heisenberg: rank D_2 is 1 at y=0 and 2 at y != 0 (so the rank-drop locus is {0})",
          r0 == 1 and r1 == 2)


# =========================================================================== Block C: ray exponents

def mono_series(k, prec):
    """(1 + eps)^k as a series, k an integer."""
    return [Fraction(math.comb(k, n)) if k >= 0 else Fraction((-1) ** n * math.comb(-k + n - 1, n))
            for n in range(prec)]


def poly_series(p, xi, prec):
    acc = [Fraction(0)] * prec
    for g, c in p.items():
        k = int(np.dot(g, xi))
        acc = [a + c * m for a, m in zip(acc, mono_series(k, prec))]
    return acc


def smith_exponents(P, xi, prec=40):
    """Elementary-divisor exponents of P(w), w = (1+eps), along the integer direction xi.
    Local Gaussian elimination with pivots of minimal order over Q[[eps]]."""
    A = [[poly_series(p, xi, prec) for p in row] for row in P]
    rows, cols = len(A), len(A[0])
    exps, avail = [], prec
    R, C = list(range(rows)), list(range(cols))
    while R and C:
        best = None
        for i in R:
            for j in C:
                o = next((n for n, x in enumerate(A[i][j][:avail]) if x != 0), None)
                if o is not None and (best is None or o < best[0]):
                    best = (o, i, j)
        if best is None:
            break
        r, pi, pj = best
        exps.append(r)
        piv = A[pi][pj]
        unit = piv[r:avail]                     # pivot = eps^r * unit
        inv = [Fraction(0)] * len(unit)         # series inverse of the unit
        inv[0] = 1 / unit[0]
        for n in range(1, len(unit)):
            inv[n] = -sum(unit[m] * inv[n - m] for m in range(1, n + 1)) / unit[0]
        newavail = avail - r
        for i in R:
            if i == pi:
                continue
            a = A[i][pj]
            f = [a[r + n] for n in range(newavail)]  # a / eps^r (a has order >= r)
            f = [sum(f[m] * inv[n - m] for m in range(n + 1)) for n in range(newavail)]
            for j in C:
                rowp = A[pi][j]
                A[i][j] = [A[i][j][n] - sum(f[m] * rowp[n - m] for m in range(n + 1)) for n in range(newavail)] \
                    + [Fraction(0)] * (prec - newavail)
        avail = newavail
        R.remove(pi)
        C.remove(pj)
    return sorted(exps), avail


def numeric_slope(P, xi, rank):
    xi = np.asarray(xi, dtype=float)
    xi = xi / np.linalg.norm(xi)
    ts = np.logspace(-3.2, -2.2, 6)
    vals = [smallest_positive_sv(mat_spec(P, t * xi), rank)[0] for t in ts]
    return float(np.polyfit(np.log(ts), np.log(vals), 1)[0])


def ray_block():
    print("\n== C. Ray exponents (Smith form over the local ring at t = 0) ==")
    cases = [
        ("torus T^2, degree 1", TORUS2, 1, [(1, 0), (0, 1), (1, 1), (2, -3)], [1]),
        ("Heisenberg, degree 1", HEIS, 1, [(1, 0), (0, 1), (1, 1), (2, -3), (5, 7)], [0, 2]),
        ("Heisenberg, degree 0", HEIS, 0, [(1, 0), (1, 1), (2, -3)], [1]),
        ("genus-2 surface, degree 1", SURF2, 1, [(1, 0, 0, 0), (1, 2, -1, 3), (2, 1, 1, -1)], [1]),
        ("5-dim Heisenberg, degree 1", HEIS5, 1, [(1, 0, 0, 0), (1, 2, -1, 3), (2, 1, 1, -1)], [0, 1, 1, 1]),
        ("Borromean rings, degree 1", BORR, 1, [(1, 2, 3), (2, -1, 5), (1, 1, -1)], [2, 2]),
    ]
    for name, ex, k, dirs, expected in cases:
        D1, D2 = build(ex)
        P = D2 if k == 1 else D1
        ok, slopes, got = True, [], None
        for xi in dirs:
            exps, avail = smith_exponents(P, xi)
            got = exps
            rank_num = np.linalg.matrix_rank(mat_spec(P, 0.0123 * np.asarray(xi, float)), tol=1e-10)
            ok &= exps == expected and rank_num == len(exps) and avail > 10
            slopes.append(numeric_slope(P, xi, len(exps)))
        ok &= all(abs(s - max(expected)) < 0.03 for s in slopes)
        check(f"ray exponents, {name}: elementary exponents {expected}, r = {max(expected)}",
              ok, f"last exact {got}; numeric slopes {', '.join(f'{s:.3f}' for s in slopes)}")
    # Borromean sanity: pure braid, chain condition, Torres-type minors give (t1-1)(t2-1)(t3-1)
    D1, D2 = build(BORR)
    perm_ok = all(not (abelian_image(r, BORR["marks"], 3)).any() for r in BORR["rels"])
    check("Borromean: (s1 s2^-1)^3 is a pure braid; relators abelianize to 0", perm_ok)
    check("Borromean: D_1 D_2 = 0 in Z[Z^3]", chain_ok(D1, D2))
    t = sp.symbols("t1:4", nonzero=True)
    to_sym = lambda p: sum(c * sp.Mul(*[t[i] ** g[i] for i in range(3)]) for g, c in p.items()) if p else 0
    Msym = sp.Matrix([[to_sym(p) for p in row] for row in D2])
    delta = (t[0] - 1) * (t[1] - 1) * (t[2] - 1)
    unit_ok = True
    for j in range(3):
        minor = Msym.extract([i for i in range(3) if i != j], [0, 1]).det()
        q = sp.factor(sp.cancel(minor / ((t[j] - 1) * delta)))
        num, den = sp.fraction(q)
        unit_ok &= (sp.Poly(num, *t).is_monomial and sp.Poly(den, *t).is_monomial
                    and abs(sp.Poly(num, *t).coeffs()[0]) == 1)
    check("Borromean: each 2x2 minor = unit * (t_j - 1)(t1-1)(t2-1)(t3-1) (Alexander polynomial check)", unit_ok)
    # generic twisted b_1 = 0 along the rays used above (b = 0 in the depth count)
    b1 = 3 - np.linalg.matrix_rank(mat_spec(D1, [0.01, 0.02, 0.03]), tol=1e-10) \
        - np.linalg.matrix_rank(mat_spec(D2, [0.01, 0.02, 0.03]), tol=1e-10)
    check("Borromean: twisted b_1 = 0 on the punctured ray xi = (1,2,3)", b1 == 0)
    # curved family X_m: the 1x1 block F^m, F = t1 + 1/t1 + t2 + 1/t2 - 1, at y0 = (1/3, 0)
    tt = sp.symbols("t", real=True)
    om = sp.exp(2 * sp.pi * sp.I / 3)

    def order_at0(expr, nmax=8):
        for n in range(nmax):
            val = sp.simplify(sp.expand_complex(sp.diff(expr, tt, n).subs(tt, 0)))
            if val != 0:
                return n
        return None

    ok = True
    for m in (1, 2, 3):
        for xi, want in [((1, 0), m), ((1, 1), m), ((0, 1), 2 * m)]:
            u1 = om * sp.exp(2 * sp.pi * sp.I * xi[0] * tt)
            u2 = sp.exp(2 * sp.pi * sp.I * xi[1] * tt)
            Fm = (u1 + 1 / u1 + u2 + 1 / u2 - 1) ** m
            ok &= order_at0(Fm, 2 * m + 2) == want
    check("curved X_m at y0=(1/3,0): exponent m on transverse rays, 2m on the tangent ray (exact)", ok)


# =========================================================================== Block D: covers

def cover_matrix(P, N, d=2):
    """Integer boundary matrix of the (Z/N)^d congruence cover from a Laurent matrix P."""
    n = N ** d
    idx = lambda g: int(np.ravel_multi_index(tuple(np.mod(g, N)), (N,) * d))
    rows, cols = len(P), len(P[0])
    M = np.zeros((rows * n, cols * n))
    elems = list(itertools.product(range(N), repeat=d))
    for i in range(rows):
        for j in range(cols):
            for h, c in P[i][j].items():
                for g in elems:
                    M[i * n + idx(np.add(g, h)), j * n + idx(g)] += c
    return M


def lam_plus(s2):
    return ((1 + 2 * s2) + math.sqrt(1 + 4 * s2)) / 2


def cover_block():
    print("\n== D. Finite congruence covers X_N (character-free filling constant) ==")
    _, D2H = build(HEIS)
    _, D2T = build(TORUS2)
    worstH, worstT, okrank, okfill, okbounds = 0.0, 0.0, True, True, True
    FH, FT, Ns = [], [], list(range(2, 21))
    for N in Ns:
        sN2 = (2 * math.sin(math.pi / N)) ** 2
        for name, P, rank, closed in [
            ("H", D2H, 2 * (N * N - 1) + 1, max(1.0, math.sqrt(lam_plus(sN2)) / sN2)),
            ("T", D2T, N * N - 1, 1 / (2 * math.sin(math.pi / N))),
        ]:
            M = cover_matrix(P, N)
            smin, snext = smallest_positive_sv(M, rank)
            okrank &= smin > 1e-3 and snext < 1e-9
            F = 1 / smin
            if name == "H":
                worstH = max(worstH, abs(F - closed) / closed)
                FH.append(F)
                if N >= 4:
                    okbounds &= N ** 2 / (4 * math.pi ** 2) <= F * (1 + 1e-12) and F <= math.sqrt(17) * N ** 2 / 16
            else:
                worstT = max(worstT, abs(F - closed) / closed)
                FT.append(F)
                okbounds &= N / (2 * math.pi) <= F * (1 + 1e-12) and F <= N / 4 + 1e-12
            if N in (5, 12):
                # the worst boundary is filled by a minimum-norm chain of norm exactly F
                U, s, Vh = np.linalg.svd(M)
                z = U[:, rank - 1]
                c = np.linalg.lstsq(M, z, rcond=None)[0]
                okfill &= abs(np.linalg.norm(c) - F) < 1e-8 * F and np.linalg.norm(M @ c - z) < 1e-9
    check("covers: numeric rank of D_2(X_N) equals the predicted rank, with a clear gap", okrank)
    check("covers, Heisenberg: F_1(X_N) = max(1, sqrt(lambda_+(s_N^2))/s_N^2), s_N = 2 sin(pi/N), N=2..20",
          worstH < 1e-9, f"max rel err {worstH:.1e}")
    check("covers, torus: F_1(T^2_N) = 1/(2 sin(pi/N)), N=2..20", worstT < 1e-9, f"max rel err {worstT:.1e}")
    check("covers: N^2/(4pi^2) <= F_1(X_N) <= sqrt(17) N^2/16 (N>=4) and N/(2pi) <= F_1(T_N) <= N/4", okbounds)
    check("covers: the minimum-norm filler of the worst unit boundary has norm F (N = 5, 12)", okfill)
    ratio = [h / t for h, t in zip(FH, FT)]
    check("covers: F_1(X_N)/F_1(T^2_N) increases strictly for N = 4..20 (ratio of order N)",
          all(b > a for a, b in zip(ratio[2:], ratio[3:])), f"N=20 ratio {ratio[-1]:.3f}")
    # asymptotic constants of the closed forms (no cover matrix needed): F (2pi/N)^2 -> 1, F (2pi/N) -> 1
    Nbig = 10 ** 5
    s2b = (2 * math.sin(math.pi / Nbig)) ** 2
    cH = math.sqrt(lam_plus(s2b)) / s2b * (2 * math.pi / Nbig) ** 2
    cT = 1 / (2 * math.sin(math.pi / Nbig)) * (2 * math.pi / Nbig)
    check("covers: closed forms give F_1(X_N)(2pi/N)^2 -> 1 and F_1(T_N)(2pi/N) -> 1 (N = 1e5)",
          abs(cH - 1) < 1e-8 and abs(cT - 1) < 1e-8, f"{cH:.10f}, {cT:.10f}")


# =========================================================================== Block E: Aomoto / Schur

def null_basis(A, tol=1e-10):
    U, s, Vh = np.linalg.svd(A)
    r = int(np.sum(s > tol))
    return Vh[r:].conj().T, U[:, :r]


def aomoto_block():
    print("\n== E. First-order (Aomoto) Hodge expansion ==")
    # expected (b on the punctured ray, number of O(t^4) eigenvalues, nullity of Q); None = only ">= b+1"
    expect = {"torus T^2": (0, 0, 0), "Heisenberg": (0, 1, 1), "Borromean rings": (0, None, None),
              "genus-2 surface": (2, 2, 2), "5-dim Heisenberg": (0, 0, 0)}
    for name, ex in [("torus T^2", TORUS2), ("Heisenberg", HEIS), ("Borromean rings", BORR),
                     ("genus-2 surface", SURF2), ("5-dim Heisenberg", HEIS5)]:
        D1, D2 = build(ex)
        d = ex["d"]
        n0, n1, n2 = 1, len(D1[0]), len(D2[0])
        ok_exp, ok_cap, ok_depth, raw_gap = True, True, True, 0.0
        for trial in range(4):
            xi = RNG.normal(size=d)
            xi /= np.linalg.norm(xi)
            Dhat0 = np.vstack([mat_spec(D1, 0 * xi), mat_spec(D2, 0 * xi).conj().T])
            Dhat1 = np.vstack([mat_deriv(D1, xi), mat_deriv(D2, xi).conj().T])
            VH, Urange = null_basis(Dhat0)
            Pi = Urange @ Urange.conj().T
            B = Dhat1 @ VH
            Q = B.conj().T @ (np.eye(Pi.shape[0]) - Pi) @ B
            Qraw = B.conj().T @ B
            q = np.sort(np.linalg.eigvalsh(Q))
            qraw = np.sort(np.linalg.eigvalsh(Qraw))
            h = VH.shape[1]
            for t in (1e-3, 1e-4):
                A1, A2 = mat_spec(D1, t * xi), mat_spec(D2, t * xi)
                lap = A1.conj().T @ A1 + A2 @ A2.conj().T
                small = np.sort(np.linalg.eigvalsh(lap))[:h] / t ** 2
                ok_exp &= np.max(np.abs(small - q)) < 200 * t
                raw_gap = max(raw_gap, float(np.max(np.abs(small - qraw))))
            # harmonic cap maps c: H_1 -> H_0 and H_2 -> H_1, and Q = c^* c + c c^*
            H0 = np.eye(n0)
            H1 = VH
            H2, _ = null_basis(mat_spec(D2, 0 * xi))
            c1 = H0.conj().T @ mat_deriv(D1, xi) @ H1
            c2 = H1.conj().T @ mat_deriv(D2, xi) @ H2
            ok_cap &= np.allclose(Q, c1.conj().T @ c1 + c2 @ c2.conj().T, atol=1e-9)
            ok_cap &= np.allclose(c1 @ c2, 0, atol=1e-9)
            null_Q = int(np.sum(q < 1e-9))
            aomoto_h1 = (h - np.linalg.matrix_rank(c1, tol=1e-9)) - np.linalg.matrix_rank(c2, tol=1e-9)
            ok_cap &= null_Q == aomoto_h1
            # depth count: b exact zeros on the punctured ray, plus one O(t^4) eigenvalue if r_1 >= 2
            t = 1e-4
            A1, A2 = mat_spec(D1, t * xi), mat_spec(D2, t * xi)
            b = n1 - np.linalg.matrix_rank(A1, tol=1e-12) - np.linalg.matrix_rank(A2, tol=1e-12)
            ev = np.sort(np.linalg.eigvalsh(A1.conj().T @ A1 + A2 @ A2.conj().T))
            n_tiny = int(np.sum(ev < t ** 3))
            eb, etiny, enull = expect[name]
            ok_depth &= b == eb and null_Q >= n_tiny
            if etiny is None:
                ok_depth &= n_tiny >= b + 1 and null_Q >= b + 1
            else:
                ok_depth &= n_tiny == etiny and null_Q == enull
        check(f"Aomoto {name}: h smallest eigenvalues of Delta_1(t xi) = t^2 eig(Q) + O(t^3), "
              "Q = B^*(I - Pi)B", ok_exp)
        check(f"Aomoto {name}: Q = c^*c + cc^* for the harmonic cap maps, c c = 0, null(Q) = Aomoto H_1",
              ok_cap)
        if name == "Heisenberg":
            check("Aomoto Heisenberg (negative control): the raw form B^*B misses the t^4 eigenvalue",
                  raw_gap > 10, f"max |lambda/t^2 - eig(B^*B)| = {raw_gap:.2f}")
        check(f"Aomoto {name}: b = {expect[name][0]} on the ray; #O(t^4) eigenvalues <= null(Q); "
              "null(Q) >= b+1 when r_1 >= 2", ok_depth)
    simplicial_cap_block()


def simplicial_cap_block(n=3):
    """Ordered simplicial torus on an n x n grid: the twisted boundary with front-vertex lifts has
    derivative 2 pi i (. cap phi_xi), phi_xi(edge) = <xi, g(edge)>, at the chain level."""
    idx = lambda i, j: (i % n) * n + (j % n)
    pos = {idx(i, j): np.array([i % n, j % n]) for i in range(n) for j in range(n)}
    edges, tris = {}, set()
    for i in range(n):
        for j in range(n):
            for tri in ([(i, j), (i + 1, j), (i + 1, j + 1)], [(i, j), (i, j + 1), (i + 1, j + 1)]):
                lifts = {idx(*p): np.array(p) for p in tri}
                key = tuple(sorted(lifts))
                tris.add(key)
                for a, b in itertools.combinations(key, 2):
                    g = (lifts[b] - lifts[a] - (pos[b] - pos[a])) // n
                    assert (a, b) not in edges or (edges[(a, b)] == g).all()
                    edges[(a, b)] = g
    V, E, T = sorted(pos), sorted(edges), sorted(tris)
    ei = {e: k for k, e in enumerate(E)}

    def bd(y):
        B1 = np.zeros((len(V), len(E)), complex)
        for k, (a, b) in enumerate(E):
            B1[b, k] += np.exp(TWO_PI_I * np.dot(edges[(a, b)], y))
            B1[a, k] -= 1
        B2 = np.zeros((len(E), len(T)), complex)
        for k, (a, b, c) in enumerate(T):
            B2[ei[(b, c)], k] += np.exp(TWO_PI_I * np.dot(edges[(a, b)], y))
            B2[ei[(a, c)], k] -= 1
            B2[ei[(a, b)], k] += 1
        return B1, B2

    ok_sq = all(np.allclose(np.dot(*bd(RNG.random(2))), 0) for _ in range(5))
    check("simplicial torus: twisted boundary squares to zero", ok_sq)
    xi = RNG.normal(size=2)
    h = 1e-6
    p1, p2 = bd(h * xi)
    m1, m2 = bd(-h * xi)
    d1, d2 = (p1 - m1) / (2 * h), (p2 - m2) / (2 * h)
    phi = {e: float(np.dot(xi, edges[e])) for e in E}
    cap1 = np.zeros_like(d1)
    for k, (a, b) in enumerate(E):
        cap1[b, k] = phi[(a, b)]                       # [a,b] cap phi = phi([a,b]) [b]
    cap2 = np.zeros_like(d2)
    for k, (a, b, c) in enumerate(T):
        cap2[ei[(b, c)], k] = phi[(a, b)]              # [a,b,c] cap phi = phi([a,b]) [b,c]
    err = max(np.max(np.abs(d1 - TWO_PI_I * cap1)), np.max(np.abs(d2 - TWO_PI_I * cap2)))
    check("simplicial torus: d/dt boundary(t xi) = 2 pi i (. cap phi_xi) on chains", err < 1e-6, f"{err:.1e}")
    cocycle = all(abs(phi[(a, b)] + phi[(b, c)] - phi[(a, c)]) < 1e-12 for a, b, c in T)
    loop1 = sum(phi[tuple(sorted((idx(i, 0), idx(i + 1, 0))))] * (1 if idx(i, 0) < idx(i + 1, 0) else -1)
                for i in range(n))
    loop2 = sum(phi[tuple(sorted((idx(0, j), idx(0, j + 1))))] * (1 if idx(0, j) < idx(0, j + 1) else -1)
                for j in range(n))
    check("simplicial torus: phi_xi is a cocycle with periods (xi_1, xi_2) on the two basic loops",
          cocycle and abs(loop1 - xi[0]) < 1e-12 and abs(loop2 - xi[1]) < 1e-12)


# =========================================================================== main

def main():
    koszul_block()
    heisenberg_block()
    ray_block()
    cover_block()
    aomoto_block()
    total = RESULTS["pass"] + len(RESULTS["fail"])
    print(f"\n{RESULTS['pass']}/{total} checks passed.")
    if RESULTS["fail"]:
        print("FAILED: " + "; ".join(RESULTS["fail"]))
        sys.exit(1)


if __name__ == "__main__":
    main()
