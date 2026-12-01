#!/usr/bin/env python3
"""Replay the finite algebra and diagnostics for Paper III, Section 4.

Run with Python, SymPy, and mpmath; no source files or external data are read.
Exact identities and rational grids are separate from high-precision diagnostics.
Neither part proves the infinite recurrence or Hausdorff-dimension assertions.
"""
from fractions import Fraction as F
import json
import math
import sys

import mpmath as mp
import sympy as sp

assert __debug__, "Assertions must be enabled; never run this verifier with -O."
COUNTS = {}


def check(group, condition):
    assert bool(condition), group
    COUNTS[group] = COUNTS.get(group, 0) + 1


u, v = sp.symbols("u v", real=True)
pi = sp.pi
H = 2 * sp.cos(2 * pi * (sp.Rational(1, 3) + u)) + 1
G = H + 2 * sp.cos(2 * pi * v) - 2
kappa = 4 * sp.sin(pi * v) ** 2
check("exact identities", sp.trigsimp(G - H + kappa) == 0)
check("exact identities", sp.simplify(G.subs(u, 0) + kappa) == 0)
check("exact identities", sp.simplify(H.subs(u, 0)) == 0)
Hminus = 2 * sp.cos(2 * pi * (-sp.Rational(1, 3) + u)) + 1
check("exact identities", sp.trigsimp(Hminus - H.subs(u, -u)) == 0)
hseries = sp.series(H, u, 0, 5).removeO().expand()
gseries = hseries + sp.series(2 * sp.cos(2 * pi * v) - 2, v, 0, 7).removeO()
check("Taylor coefficients", hseries.coeff(u, 1) == -2 * sp.sqrt(3) * pi)
check("Taylor coefficients", hseries.coeff(u, 2) == 2 * pi ** 2)
check("Taylor coefficients", hseries.coeff(u, 3) == 4 * sp.sqrt(3) * pi ** 3 / 3)
check("Taylor coefficients", hseries.coeff(u, 4) == -2 * pi ** 4 / 3)
check("Taylor coefficients", gseries.expand().coeff(v, 2) == -4 * pi ** 2)
check("Taylor coefficients", gseries.expand().coeff(v, 4) == 4 * pi ** 4 / 3)
check("Taylor coefficients", gseries.expand().coeff(v, 6) == -8 * pi ** 6 / 45)
c2, c4 = sp.symbols("c2 c4")
curve_series = sp.series(G.subs(u, c2 * v ** 2 + c4 * v ** 4), v, 0, 6).removeO().expand()
solution = sp.solve([curve_series.coeff(v, 2), curve_series.coeff(v, 4)], (c2, c4), dict=True)[0]
check("Taylor coefficients", sp.simplify(solution[c2] + 2 * pi / sp.sqrt(3)) == 0)
check("Taylor coefficients", sp.simplify(solution[c4] - 2 * sp.sqrt(3) * pi ** 3 / 3) == 0)

# The exact singular value is |g| sqrt(g^2 + (g+K)^2).
# Check the two algebraic ingredients of the norm equivalence.
z, k = sp.symbols("z k", nonnegative=True)
for sign in [-1, 1]:
    norm2 = z ** 2 + (sign * z + k) ** 2
    # norm >= (z+k)/3 and norm <= 2(z+k), via nonnegative coefficients.
    for poly in [sp.expand(9 * norm2 - (z + k) ** 2),
                 sp.expand(4 * (z + k) ** 2 - norm2)]:
        # The negative cross term in the first inequality needs completion of squares.
        if sign == -1 and poly == sp.expand(9 * norm2 - (z + k) ** 2):
            check("norm bounds", sp.expand(poly - (8 * (k - sp.Rational(5, 4) * z) ** 2
                                                       + sp.Rational(9, 2) * z ** 2)) == 0)
        else:
            check("norm bounds", all(c >= 0 for c in sp.Poly(poly, z, k).coeffs()))

alpha, theta, s, ell = sp.symbols("alpha theta s ell", positive=True)
Dtheta = (3 + alpha - 3 * theta) / (1 + alpha - 2 * theta)
C = 1 + 2 / (1 + alpha)
B = (3 + alpha / 4) / (1 + alpha / 2)
check("symbolic covering", sp.simplify(sp.diff(Dtheta, theta)
                                     - (3 - alpha) / (1 + alpha - 2 * theta) ** 2) == 0)
check("symbolic covering", sp.simplify(Dtheta.subs(theta, 0) - C) == 0)
check("symbolic covering", sp.simplify(Dtheta.subs(theta, alpha / 4) - B) == 0)
check("phase transitions", sp.simplify(B.subs(alpha, sp.Rational(4, 3))) == 2)
check("phase transitions", sp.simplify((B - C).subs(alpha, 3)) == 0)
check("phase transitions", sp.factor(B - C) == -alpha * (alpha - 3) / ((alpha + 1) * (alpha + 2) * 2))
check("phase transitions", sp.simplify(B.subs(alpha, 8) - 3 / (1 + sp.Rational(8, 4))) == 0)

# Count one width-sized ball per arclength-width interval, then q^2 inverse images.
shell_exponent = 2 + alpha - 3 * theta - (1 + alpha - 2 * theta) * s
check("symbolic covering", sp.simplify(shell_exponent -
                                      ((1 + alpha - 2 * theta) * (Dtheta - s) - 1)) == 0)
check("symbolic covering", sp.simplify(shell_exponent.subs({alpha: 3, s: sp.Rational(3, 2)})) == -1)
Dgeneral = (3 + alpha - (ell + 1) * theta) / (1 + alpha - ell * theta)
check("general finite type", sp.simplify(sp.diff(Dgeneral, theta) -
                                        (2 * ell - 1 - alpha) / (1 + alpha - ell * theta) ** 2) == 0)
check("general finite type", sp.simplify(Dgeneral.subs(theta, alpha / (2 * ell)) -
                                        (3 + alpha / 2 - alpha / (2 * ell)) / (1 + alpha / 2)) == 0)


def collar(a):
    return 1 + F(2, 1) / (1 + a)


def bulge(a):
    return (3 + a / 4) / (1 + a / 2)


def dimension(a):
    return min(F(2), max(collar(a), bulge(a)))


alphas = sorted(set([F(j, 10) for j in range(1, 161)] + [F(4, 3), F(3), F(8), F(50)]))
for a in alphas:
    expected = F(2) if a <= F(4, 3) else bulge(a) if a <= 3 else collar(a)
    check("phase grid", dimension(a) == expected)
    for j in range(101):
        t = a * F(j, 400)
        d = (3 + a - 3 * t) / (1 + a - 2 * t)
        check("all sampled shell exponents", d <= max(collar(a), bulge(a)))
        if a == 3:
            check("critical shells", d == F(3, 2))
    # Every actual dyadic shell down to the bulge scale, without a theta grid.
    for log2q in [8, 17, 40, 100]:
        J = int(a * log2q / 4)
        for j in range(J + 1):
            t = F(j, log2q)
            # Ambient dimension provides the cap; covering convergence uses the uncapped envelope.
            test_s = max(collar(a), bulge(a)) + F(1, 100)
            exponent = 2 + a - 3 * t - (1 + a - 2 * t) * test_s
            check("every dyadic shell", exponent < -1)
        # A finite geometric sum must lie between its largest term and N times it.
        test_s = float(dimension(a) + F(1, 100))
        logs = [(3 - 2 * test_s) * (-j) for j in range(J + 1)]
        top = max(logs)
        normalized_sum = math.fsum(2 ** (x - top) for x in logs)
        check("dyadic geometric sums", 1 <= normalized_sum <= J + 1 + 1e-9)

for l in range(1, 9):
    critical = F(2 * l - 1)
    full = F(2 * l, l + 1)
    for a in alphas:
        bc = (3 + a / 2 - a / (2 * l)) / (1 + a / 2)
        d = min(F(2), max(collar(a), bc))
        expected = F(2) if a <= full else bc if a <= critical else collar(a)
        check("general phase grids", d == expected)
        if bc > collar(a):
            check("eligible maximizing scale", a / (2 * l) < 1)

# A profile with an interior breakpoint can genuinely beat its endpoints.
vertices = [(F(0), F(8)), (F(1, 4), F(1)), (F(1, 2), F(4))]
vertex_dims = [1 + (2 - t) / (1 + h) for t, h in vertices]
check("piecewise profile", vertex_dims == [F(11, 9), F(15, 8), F(13, 10)])
for (left, hl), (right, hr) in zip(vertices, vertices[1:]):
    for j in range(101):
        t = left + (right - left) * F(j, 100)
        ht = hl + (hr - hl) * F(j, 100)
        check("piecewise profile", ht >= t)
        check("piecewise profile", 1 + (2 - t) / (1 + ht) <= max(vertex_dims))

# Exact interval intersections test the uniform Fourier covariance bound with
# arbitrary shifts and unrestricted residues, independently of the exponent algebra.
def inverse_intervals(p, center, radius):
    intervals = []
    for n in range(-1, p + 1):
        lo = max(F(0), (center + n - radius) / p)
        hi = min(F(1), (center + n + radius) / p)
        if hi > lo:
            intervals.append((lo, hi))
    return intervals


def intersection_measure(first, second):
    return sum(max(F(0), min(b, d) - max(a, c))
               for a, b in first for c, d in second)


primes = [2, 3, 5, 7, 11]
for i, p in enumerate(primes):
    for q in primes[i + 1:]:
        for center_p in [F(0), F(1, 3), F(19, 20)]:
            for center_q in [F(1, 7), F(9, 10)]:
                rp, rq = F(1, 17), F(2, 23)
                actual = intersection_measure(inverse_intervals(p, center_p, rp),
                                              inverse_intervals(q, center_q, rq))
                check("prime covariance finite check", abs(actual - 4 * rp * rq) <= F(1, 3 * p * q))

for N in range(1, 13):
    for L in range(1, 6):
        polynomial = u ** (4 * N) + u ** (2 * N) * (u ** N + u ** (2 * L)) ** 2
        lowest = min(monomial[0] for monomial, coeff in sp.Poly(polynomial, u).terms() if coeff)
        check("counterexample arc orders", lowest == 2 * (N + min(N, 2 * L)))

# High precision diagnostics: cancellation near G=0 makes float64 unsuitable.
mp.mp.dps = 85
for j in range(1, 16):
    t = mp.mpf(10) ** (-j)
    Kv = 4 * mp.sin(mp.pi * t) ** 2
    check("numeric Taylor diagnostics", abs(Kv / t ** 2 - 4 * mp.pi ** 2) < 14 * mp.pi ** 4 * t ** 2)
    for power in [1, 2, 3, 4, 6]:
        gv = t ** power
        for sign in [-1, 1]:
            gv_signed = sign * gv
            hv = Kv + gv_signed
            y1 = mp.acos((hv - 1) / 2) / (2 * mp.pi)
            Gv = 2 * mp.cos(2 * mp.pi * y1) + 2 * mp.cos(2 * mp.pi * t) - 1
            check("coordinate inversion diagnostics", abs(Gv - gv_signed) < mp.mpf('1e-78'))
            actual = abs(gv_signed) * mp.sqrt(gv_signed ** 2 + hv ** 2)
            model = abs(gv_signed) * (abs(gv_signed) + Kv)
            check("numeric norm diagnostics", mp.mpf(1) / 3 <= actual / model <= 2)
    for e in [t ** 2, t ** 4, t ** 6]:
        exact_width = 2 * e / (mp.sqrt(Kv ** 2 + 4 * e) + Kv)
        model_width = min(mp.sqrt(e), e / Kv)
        check("width interpolation diagnostics", model_width / 2 <= exact_width <= model_width)

# Determinantal identity: ratio of squared minor norms equals harmonic singular value.
for lambdas in [[F(1), F(4)], [F(1, 100), F(3), F(100)], [F(7)]]:
    R = len(lambdas)
    delta_R = math.prod(lambdas)
    delta_prev = sum(delta_R / x for x in lambdas)
    ratio = delta_R / delta_prev
    check("minor-ratio finite check", ratio <= min(lambdas) <= R * ratio)

result = {
    'status': 'PASS',
    'scope': 'Exact finite algebra and sampled diagnostics; infinite proofs are in Section 4.',
    'python': sys.version.split()[0],
    'sympy': sp.__version__,
    'mpmath': mp.__version__,
    'checks': COUNTS,
    'total_checks': sum(COUNTS.values()),
    'curve_Taylor_coefficients': {str(k): str(val) for k, val in solution.items()},
}
print(json.dumps(result, indent=2))
