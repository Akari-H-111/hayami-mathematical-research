#!/usr/bin/env python3
"""Verifier for Section 3 of Information Topology Paper III
(congruence-tower filling growth and curved-locus arithmetic).

Run:  python -B verify_p3_congruence.py
Needs numpy, mpmath and sympy. Exits with status 1 if any check fails.

Curve: G(y) = 2cos(2 pi y1) + 2cos(2 pi y2) - 1, g(N) = min{|G(y)| : y in T^2[N], G(y) != 0}.
Checks:
  A. the 20 torsion zeros: exact test on (Z/30)^2 in Z[x]/Phi_30, the Galois-norm gap 5^-3,
     the 8 order-12 zeros, and the ten 2+3 splittings of the five-term sum;
  B. brute force: every zero of G on (Z/N)^2, N <= 200, is one of the 20 (exact test mod Phi_N);
  C. the curvature identity on F_c = 0 (sympy), gradients and tangent slopes at the torsion zeros;
  D. the 5_2 knot: Fox calculus row (Delta, -Delta) and Fill_1(Y_N) ||N theta|| / N for N <= 5000;
  E. g(N) for N <= 1500: 3 | N gives N^2 g(N) <= 4 pi^2, the record exponent at N = 1249,
     sup_{7 <= N <= 1500} N^(4/3) g(N) <= 9.6, and the exponential Galois lower bound;
  F. chords at all 16 irrational-tangent torsion zeros (160 digits), N up to > 1e24:
     sign change on [s0/2, 2 s0], n0 | N, and 0 < N^(7/3) |G| <= 50;
  G. the N^(1/3)-window bound at the golden point.
"""
import sys
from fractions import Fraction as Fr
from math import gcd, lcm, pi, sqrt, cos

import numpy as np
import mpmath as mp
import sympy as sp

RESULTS = []


def check(name, ok, info=""):
    RESULTS.append((name, bool(ok)))
    print(f"[{'PASS' if ok else 'FAIL'}] {name}" + (f"  ({info})" if info else ""))


# ---------------------------------------------------------------- exact cyclotomic arithmetic
_CYC = {}


def cyclotomic(n):
    """Integer coefficients of Phi_n, lowest degree first."""
    if n not in _CYC:
        x = sp.Symbol("x")
        _CYC[n] = [int(c) for c in reversed(sp.Poly(sp.cyclotomic_poly(n, x), x).all_coeffs())]
    return _CYC[n]


def is_zero_mod_phi(coeffs, n):
    """coeffs: integer list in powers of zeta_n (length n). True iff sum c_k zeta_n^k == 0."""
    p = list(coeffs)
    phi = cyclotomic(n)
    d = len(phi) - 1
    for k in range(len(p) - 1, d - 1, -1):  # Phi_n is monic: reduce from the top
        c = p[k]
        if c:
            for i in range(d + 1):
                p[k - d + i] -= c * phi[i]
    return all(c == 0 for c in p[:d])


def G_is_zero(a, b, N):
    """Exact test of 2cos(2 pi a/N) + 2cos(2 pi b/N) - 1 == 0 in Z[zeta_N]."""
    c = [0] * N
    for e in (a, -a, b, -b):
        c[e % N] += 1
    c[0] -= 1
    return is_zero_mod_phi(c, N)


def Gf(y1, y2):
    return 2 * mp.cos(2 * mp.pi * y1) + 2 * mp.cos(2 * mp.pi * y2) - 1


def frac_order(p):
    return lcm(p[0].denominator, p[1].denominator)


# The claimed list of 20 torsion zeros
ZEROS = set()
for s in (Fr(1, 3), Fr(2, 3)):
    ZEROS |= {(Fr(0), s), (s, Fr(0))}
for u in (Fr(1, 4), Fr(3, 4)):
    for v in (Fr(1, 6), Fr(5, 6)):
        ZEROS |= {(u, v), (v, u)}
for u in (Fr(1, 10), Fr(9, 10)):
    for v in (Fr(3, 10), Fr(7, 10)):
        ZEROS |= {(u, v), (v, u)}


def section_A():
    print("\n== A. torsion zeros: Mann case 5 on (Z/30)^2 and the 2+3 splittings ==")
    mp.mp.dps = 40
    zeros30, minnz = set(), mp.inf
    for a in range(30):
        for b in range(30):
            if G_is_zero(a, b, 30):
                zeros30.add((Fr(a, 30), Fr(b, 30)))
            else:
                minnz = min(minnz, abs(Gf(mp.mpf(a) / 30, mp.mpf(b) / 30)))
    gap = mp.mpf(5) ** -3
    check("exact zeros of G on (Z/30)^2: 12 points (orders 3 and 10)",
          len(zeros30) == 12 and {frac_order(p) for p in zeros30} == {3, 10},
          f"found {len(zeros30)}")
    check("every nonzero value on (Z/30)^2 exceeds the Galois-norm gap 5^-3",
          minnz >= gap, f"min nonzero |G| = {mp.nstr(minnz, 6)} >= {mp.nstr(gap, 4)}")
    # Galois-norm consistency: product of the 4 real conjugates is a nonzero integer
    ok = True
    for a in range(30):
        for b in range(30):
            if (Fr(a, 30), Fr(b, 30)) in zeros30:
                continue
            prod = mp.mpf(1)
            for c in (1, 7, 11, 13):  # (Z/30)^* / {+-1}
                prod *= Gf(mp.mpf(c * a) / 30, mp.mpf(c * b) / 30)
            ok &= abs(prod - mp.nint(prod)) < mp.mpf(10) ** -25 and mp.nint(prod) != 0
    check("Galois norm N_{Q(zeta_30)^+/Q}(G) is a nonzero integer at all 888 nonzeros", ok)
    # order-12 points
    z12 = {p for p in ZEROS if frac_order(p) == 12}
    check("the 8 order-12 points are exact zeros (in Z[zeta_12])",
          len(z12) == 8 and all(G_is_zero(int(p[0] * 12), int(p[1] * 12), 12) for p in z12))
    # the ten 2+3 splittings of {x, 1/x, y, 1/y, -1}; solve each over roots of unity of order <= 60
    # A 2-subset {s, t} sums to 0, the 3-subset sums to 0. Enumerate all (a, b) in (Z/60)^2 and
    # (Z/60 is enough: each case forces x, y to have order dividing 4, 6 or 3) record which splitting works.
    N = 60
    found = set()
    terms = lambda a, b: [(a) % N, (-a) % N, (b) % N, (-b) % N, N // 2]  # exponents of zeta_60
    for a in range(N):
        for b in range(N):
            T = terms(a, b)
            for i in range(5):
                for j in range(i + 1, 5):
                    two = [0] * N
                    two[T[i]] += 1
                    two[T[j]] += 1
                    three = [0] * N
                    for k in range(5):
                        if k not in (i, j):
                            three[T[k]] += 1
                    if is_zero_mod_phi(two, N) and is_zero_mod_phi(three, N):
                        found.add((Fr(a, N), Fr(b, N)))
    expect = {p for p in ZEROS if frac_order(p) in (3, 12)}
    check("2+3 splittings over (Z/60)^2 give exactly the 4 order-3 and 8 order-12 points",
          found == expect, f"{len(found)} points")
    allz = zeros30 | z12
    check("union is the claimed list of 20 torsion zeros, orders {3,10,12} with counts 4,8,8",
          allz == ZEROS and sorted(frac_order(p) for p in allz).count(10) == 8
          and sorted(frac_order(p) for p in allz).count(3) == 4)


def section_B():
    print("\n== B. brute force: zeros of G on (Z/N)^2 for 2 <= N <= 200 ==")
    extra, total = set(), 0
    for N in range(2, 201):
        c = 2 * np.cos(2 * np.pi * np.arange(N) / N)
        A, B = np.nonzero(np.abs(c[:, None] + c[None, :] - 1) < 1e-9)
        for a, b in zip(A, B):
            if G_is_zero(int(a), int(b), N):
                total += 1
                p = (Fr(int(a), N), Fr(int(b), N))
                if p not in ZEROS:
                    extra.add(p)
    check("no torsion zero of G outside the list of 20 for N <= 200", not extra,
          f"{total} exact grid zeros found, all in the list")


def section_C():
    print("\n== C. curvature identity on F_c = 0 and tangents at the torsion zeros ==")
    y1, y2, c = sp.symbols("y1 y2 c", real=True)
    F = 2 * sp.cos(2 * sp.pi * y1) + 2 * sp.cos(2 * sp.pi * y2) - c
    K = -(F.diff(y1, 2) * F.diff(y2) ** 2 + F.diff(y2, 2) * F.diff(y1) ** 2)
    u, v = sp.symbols("u v")
    Kuv = sp.expand(K.subs({sp.sin(2 * sp.pi * y1): sp.sqrt(1 - u ** 2),
                            sp.sin(2 * sp.pi * y2): sp.sqrt(1 - v ** 2),
                            sp.cos(2 * sp.pi * y1): u, sp.cos(2 * sp.pi * y2): v}))
    diff = sp.simplify(sp.expand(Kuv.subs(v, c / 2 - u) - 64 * sp.pi ** 4 * c * (1 - u * (c / 2 - u))))
    check("-(F11 F2^2 + F22 F1^2) = 64 pi^4 c (1 - cos 2pi y1 cos 2pi y2) on F_c = 0", diff == 0)
    # AM-GM lower bound
    cc = sp.Symbol("cc", positive=True)
    check("1 - uv >= 1 - c^2/16 when u + v = c/2 (AM-GM identity)",
          sp.expand((1 - u * (cc / 2 - u)) - (1 - cc ** 2 / 16) - (u - cc / 4) ** 2) == 0)
    # random numerical check of the identity on the curve for several c
    rng = np.random.default_rng(1)
    ok = True
    for cv in (0.3, 1.0, 2.0, 3.0, 3.9):
        for _ in range(50):
            a = rng.uniform(0, 1)
            cb = cv / 2 - cos(2 * pi * a)
            if abs(cb) > 1:
                continue
            b = np.arccos(cb) / (2 * pi)
            f1, f2 = -4 * pi * np.sin(2 * pi * a), -4 * pi * np.sin(2 * pi * b)
            f11, f22 = -8 * pi ** 2 * cos(2 * pi * a), -8 * pi ** 2 * cos(2 * pi * b)
            lhs = -(f11 * f2 ** 2 + f22 * f1 ** 2)
            rhs = 64 * pi ** 4 * cv * (1 - cos(2 * pi * a) * cos(2 * pi * b))
            ok &= abs(lhs - rhs) < 1e-8 * abs(rhs) and rhs >= 64 * pi ** 4 * cv * (1 - cv ** 2 / 16) - 1e-8
    check("identity and lower bound hold at 250 random curve points, c in {0.3,1,2,3,3.9}", ok)
    G = F.subs(c, 1)
    slopes = {}
    for P in [(sp.Rational(1, 3), 0), (sp.Rational(1, 10), sp.Rational(3, 10)), (sp.Rational(1, 4), sp.Rational(1, 6))]:
        g1 = sp.nsimplify(sp.simplify(G.diff(y1).subs({y1: P[0], y2: P[1]})))
        g2 = sp.nsimplify(sp.simplify(G.diff(y2).subs({y1: P[0], y2: P[1]})))
        slopes[P] = None if g2 == 0 else sp.simplify(-g1 / g2)
    phi = (1 + sp.sqrt(5)) / 2
    check("tangent at (1/3,0) is vertical (rational)", slopes[(sp.Rational(1, 3), 0)] is None)
    check("tangent slope at (1/10,3/10) is -1/phi",
          sp.simplify(slopes[(sp.Rational(1, 10), sp.Rational(3, 10))] + 1 / phi) == 0)
    check("tangent slope at (1/4,1/6) is -2/sqrt(3)",
          sp.simplify(slopes[(sp.Rational(1, 4), sp.Rational(1, 6))] + 2 / sp.sqrt(3)) == 0)
    # G(1/3, y) = -4 sin^2(pi y)
    check("G(1/3, y) = -4 sin^2(pi y)",
          sp.simplify(sp.expand_trig(G.subs(y1, sp.Rational(1, 3)) + 4 * sp.sin(sp.pi * y2) ** 2)) == 0)


def fox_abelianized(word, gen):
    """Abelianized Fox derivative d(word)/d(gen) with a, b -> t. Returns {exponent: coeff}."""
    out, pref = {}, 0
    for g, e in word:
        if g == gen:
            if e == 1:
                out[pref] = out.get(pref, 0) + 1
            else:
                out[pref - 1] = out.get(pref - 1, 0) - 1
        pref += e
    return {k: v for k, v in out.items() if v}


def section_D():
    print("\n== D. the 5_2 knot (d = 1) ==")
    p, q = 7, 3
    eps = [(-1) ** ((i * q) // p) for i in range(1, p)]
    w = [("b" if i % 2 == 0 else "a", eps[i]) for i in range(p - 1)]
    inv = lambda wd: [(g, -e) for g, e in reversed(wd)]
    rel = [("a", 1)] + w + [("b", -1)] + inv(w)   # a w b^-1 w^-1
    da, db = fox_abelianized(rel, "a"), fox_abelianized(rel, "b")
    shift = min(da)
    norm = {k - shift: v for k, v in da.items()}
    delta = {0: 2, 1: -3, 2: 2}
    sgn = 1 if norm == delta else (-1 if {k: -v for k, v in norm.items()} == delta else 0)
    check("Schubert presentation of b(7,3): d r/d a = +-t^j (2t^2 - 3t + 2)", sgn != 0, f"{norm}")
    check("d r/d b = - d r/d a after abelianization", {k: -v for k, v in db.items()} == da)
    mp.mp.dps = 40
    th = mp.acos(mp.mpf(3) / 4) / (2 * mp.pi)
    alpha = (3 + 1j * sqrt(7)) / 4
    check("alpha = (3 + i sqrt7)/4 is a unimodular root of Delta, theta = arccos(3/4)/(2 pi)",
          abs(abs(alpha) - 1) < 1e-15 and abs(2 * alpha ** 2 - 3 * alpha + 2) < 1e-14,
          f"theta = {mp.nstr(th, 15)}")
    thf = float(th)
    lo, hi = 1e9, 0.0
    for N in range(2, 5001):
        t = np.exp(2j * np.pi * np.arange(N) / N)
        fill = 1 / (sqrt(2) * np.abs(2 * t * t - 3 * t + 2).min())
        x = N * thf
        r = fill * abs(x - round(x)) / N
        lo, hi = min(lo, r), max(hi, r)
    check("Fill_1(Y_N) ||N theta|| / N in [0.03, 0.09] for 2 <= N <= 5000 (two-sided d=1 theorem)",
          0.03 <= lo and hi <= 0.09, f"range [{lo:.4f}, {hi:.4f}]")
    # constants of the Baker-Wustholz bound
    C22 = 18 * mp.factorial(3) * 2 ** 3 * (32 * 2) ** 4 * mp.log(8)
    hprime_alpha = max(mp.log(2) / 2, abs(2 * mp.pi * th) / 2, mp.mpf(1) / 2)
    kappa = C22 * hprime_alpha * (mp.pi / 2)
    check("Baker-Wustholz constants for 5_2: h'(alpha) = 1/2, C(2,2) ~ 3.01e10, kappa ~ 2.37e10",
          hprime_alpha == mp.mpf(1) / 2 and abs(C22 / 3.01e10 - 1) < 0.01 and abs(kappa / 2.37e10 - 1) < 0.01,
          f"C(2,2) = {mp.nstr(C22, 4)}, kappa = {mp.nstr(kappa, 4)}")


def totient(n):
    return sum(1 for k in range(1, n + 1) if gcd(k, n) == 1)


def g_of_N(N):
    """Return (g(N), (a, b)) with exact exclusion of the torsion zeros."""
    c = 2 * np.cos(2 * np.pi * np.arange(N) / N)
    order = np.argsort(c)
    cs = c[order]
    target = 1 - c
    idx = np.searchsorted(cs, target)
    best, arg = np.inf, None
    for a in range(N):
        for j in range(idx[a] - 3, idx[a] + 4):
            if 0 <= j < N:
                b = int(order[j])
                if (Fr(a, N), Fr(b, N)) in ZEROS:
                    continue
                val = abs(c[a] + cs[j] - 1)
                if val < best:
                    best, arg = val, (a, b)
    a, b = arg
    exact = abs(Gf(mp.mpf(a) / N, mp.mpf(b) / N))
    return exact, arg


def section_E():
    print("\n== E. g(N) for 3 <= N <= 1500 ==")
    mp.mp.dps = 30
    ok3, ok43, okgal = True, True, True
    sup43, recN, recE = 0, None, 0
    for N in range(3, 1501):
        g, _ = g_of_N(N)
        if g == 0:
            ok43 = False
            continue
        if N % 3 == 0:
            ok3 &= N * N * g <= 4 * mp.pi ** 2 * (1 + 1e-12)
        if N >= 7:
            sup43 = max(sup43, g * mp.mpf(N) ** (mp.mpf(4) / 3))
        e = -mp.log(g) / mp.log(N)
        if e > recE:
            recE, recN = e, N
        okgal &= g >= mp.mpf(5) ** (1 - mp.mpf(totient(N)) / 2) * (1 - mp.mpf(10) ** -20)
        if N == 1249:
            e1249 = e
    check("3 | N implies N^2 g(N) <= 4 pi^2 (point (1/3, 1/N))", ok3)
    check("N = 1249 has exponent -log g / log N = 2.8438 (record for N <= 1500)",
          abs(e1249 - mp.mpf("2.8438")) < 5e-5 and recN == 1249, f"{mp.nstr(e1249, 6)}; record at N = {recN}")
    check("sup over 7 <= N <= 1500 of N^(4/3) g(N) <= 9.6 (N = 3, 6 give 12.98, 10.90)", ok43 and sup43 <= 9.6, f"sup = {mp.nstr(sup43, 5)}")
    check("Galois lower bound g(N) >= 5^(1 - phi(N)/2) for 3 <= N <= 1500", okgal)


def cont_frac_convergents(x, n):
    a, y = [], x
    for _ in range(n):
        ai = int(mp.floor(y))
        a.append(ai)
        y = 1 / (y - ai)
    p0, q0, p1, q1 = 1, 0, a[0], 1
    out = [(p1, q1)]
    for ai in a[1:]:
        p0, q0, p1, q1 = p1, q1, ai * p1 + p0, ai * q1 + q0
        out.append((p1, q1))
    return a, out


def chord_scan():
    """Run the chords of section F; return the counts and extremes (also used by the figure builders)."""
    mp.mp.dps = 160
    pts = sorted(p for p in ZEROS if frac_order(p) in (10, 12))
    worst, maxN, allok, nchords, cf_ok = mp.mpf(0), 0, True, 0, True
    maxN_by_order = {10: 0, 12: 0}
    for P in pts:
        n0 = frac_order(P)
        y = (mp.mpf(P[0].numerator) / P[0].denominator, mp.mpf(P[1].numerator) / P[1].denominator)
        g1 = -4 * mp.pi * mp.sin(2 * mp.pi * y[0])
        g2 = -4 * mp.pi * mp.sin(2 * mp.pi * y[1])
        h1 = -8 * mp.pi ** 2 * mp.cos(2 * mp.pi * y[0])
        h2 = -8 * mp.pi ** 2 * mp.cos(2 * mp.pi * y[1])
        beta = g2 / g1   # L(w) = g1 (u + beta v); tangent u = -beta v
        sign_b = 1 if beta > 0 else -1
        pq, conv = cont_frac_convergents(abs(beta), 60)
        cf_ok &= max(pq[1:40]) <= 6
        for (p, q) in conv[3:]:
            if q < 3:
                continue
            for s in (1, -1):
                w = (s * (-sign_b * p), s * q)
                L = g1 * w[0] + g2 * w[1]
                Q = (h1 * w[0] ** 2 + h2 * w[1] ** 2) / 2
                if not (L * Q < 0):
                    continue
                s0 = -L / Q
                f = lambda t: Gf(y[0] + t * w[0], y[1] + t * w[1])
                lo, hi = s0 / 2, 2 * s0
                if not (f(lo) * f(hi) < 0):
                    allok = False
                    continue
                for _ in range(600):   # bisection: the root stays inside [s0/2, 2 s0]
                    mid = (lo + hi) / 2
                    if f(lo) * f(mid) <= 0:
                        hi = mid
                    else:
                        lo = mid
                sstar = (lo + hi) / 2
                N = n0 * int(mp.nint(1 / (n0 * sstar)))
                if N <= 1000 or N > 10 ** 40:
                    continue
                val = abs(Gf(y[0] + mp.mpf(w[0]) / N, y[1] + mp.mpf(w[1]) / N))
                ratio = val * mp.mpf(N) ** (mp.mpf(7) / 3)
                nchords += 1
                allok &= (N % n0 == 0) and val > mp.mpf(10) ** -140 and ratio <= 50
                worst = max(worst, ratio)
                maxN = max(maxN, N)
                maxN_by_order[n0] = max(maxN_by_order[n0], N)
    return dict(nchords=nchords, worst=worst, maxN=maxN, allok=allok, cf_ok=cf_ok, maxN_by_order=maxN_by_order)


def section_F():
    print("\n== F. chords at the 16 irrational-tangent torsion zeros (160 digits) ==")
    r = chord_scan()
    nchords, worst, maxN, allok, cf_ok, maxN_by_order = (
        r["nchords"], r["worst"], r["maxN"], r["allok"], r["cf_ok"], r["maxN_by_order"])
    check("tangent slopes at all 16 points have partial quotients <= 6 (quadratic irrationals)", cf_ok)
    check(f"{nchords} chords: sign change on [s0/2, 2 s0], n0 | N, 0 < N^(7/3)|G| <= 50, N up to > 1e24",
          allok and min(maxN_by_order.values()) > 10 ** 24, f"max N^(7/3)|G| = {mp.nstr(worst, 5)}, max N = {mp.nstr(mp.mpf(maxN), 4)}")


def section_G():
    print("\n== G. the N^(1/3)-window at the golden point (1/10, 3/10) ==")
    mp.mp.dps = 30
    P = (mp.mpf(1) / 10, mp.mpf(3) / 10)
    ok, lo = True, mp.inf
    for N in range(1000, 20001, 1000):
        R = int(0.5 * N ** (1 / 3))
        m = mp.inf
        for u in range(-R, R + 1):
            for v in range(-R, R + 1):
                if (u, v) != (0, 0) and u * u + v * v <= R * R:
                    m = min(m, abs(Gf(P[0] + mp.mpf(u) / N, P[1] + mp.mpf(v) / N)))
        lo = min(lo, m * mp.mpf(N) ** (mp.mpf(4) / 3))
    check("min of |G| over 0 < |w| <= N^(1/3)/2 is >= 0.5 N^(-4/3) for N = 1000..20000",
          lo >= 0.5, f"min N^(4/3) |G| = {mp.nstr(lo, 5)}")


if __name__ == "__main__":
    section_A()
    section_B()
    section_C()
    section_D()
    section_E()
    section_F()
    section_G()
    n_pass = sum(ok for _, ok in RESULTS)
    print(f"\n{n_pass}/{len(RESULTS)} checks PASS")
    sys.exit(0 if n_pass == len(RESULTS) else 1)
