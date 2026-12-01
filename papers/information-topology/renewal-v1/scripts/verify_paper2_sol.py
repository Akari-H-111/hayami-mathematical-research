#!/usr/bin/env python3
"""Check finite identities and numerical examples from the core of Paper II."""

import math

import numpy as np
import sympy as sp


def check_curve_and_betti():
    u, v = sp.symbols("u v", real=True)
    curve = 2 * sp.cos(2 * sp.pi * u) + 2 * sp.cos(2 * sp.pi * v) - 1
    coordinates = (u, v)
    for coordinate in coordinates:
        assert sp.diff(curve, coordinate) == -4 * sp.pi * sp.sin(2 * sp.pi * coordinate)
    critical_coordinates = (0, sp.Rational(1, 2))
    critical_values = {
        curve.subs({u: a, v: b}) for a in critical_coordinates for b in critical_coordinates
    }
    assert critical_values == {-5, -1, 3}

    base = {u: sp.Rational(1, 3), v: 0}
    assert curve.subs(base) == 0
    normal_derivative = sp.diff(curve, u).subs(base)
    assert normal_derivative == -2 * sp.pi * sp.sqrt(3)
    assert sp.diff(curve, v).subs(base) == 0
    curvature = sp.simplify(-sp.diff(curve, v, 2).subs(base) / normal_derivative)
    assert curvature == -4 * sp.pi / sp.sqrt(3)

    offset = sp.symbols("offset", real=True)
    on_normal = curve.subs({u: base[u] + offset, v: 0})
    offsets = np.geomspace(1e-6, 1e-3, 16)
    values = 2 * np.cos(2 * np.pi * (1 / 3 + offsets)) + 1
    for power in (1, 2, 3):
        row = on_normal**power
        for order in range(power):
            assert sp.simplify(sp.diff(row, offset, order).subs(offset, 0)) == 0
        coefficient = sp.diff(row, offset, power).subs(offset, 0) / sp.factorial(power)
        assert sp.simplify(coefficient - normal_derivative**power) == 0
        costs = np.abs(values) ** -power
        slope = np.polyfit(-np.log(offsets), np.log(costs), 1)[0]
        assert abs(slope - power) < 0.002, (power, slope)
        asymptotic_constant = float(abs(normal_derivative) ** -power)
        assert np.isclose(costs[0] * offsets[0] ** power, asymptotic_constant, rtol=1e-5)

    dimensions_at_four = [1 + sp.Rational(2 * m, m + 4) for m in (1, 2, 3)]
    assert dimensions_at_four == [sp.Rational(7, 5), sp.Rational(5, 3), sp.Rational(13, 7)]

    unitary_zero = (-1 + sp.I * sp.sqrt(3)) / 2
    nonunitary_zero = (-7 + sp.sqrt(13)) / 6
    samples = (
        (unitary_zero, 1, (0, 0, 0, 1, 1)),
        (1, sp.conjugate(unitary_zero), (0, 0, 0, 1, 1)),
        (3, nonunitary_zero, (0, 0, 0, 1, 1)),
        (-1, 1, (0, 0, 0, 0, 0)),
        (sp.I, 1, (0, 0, 0, 0, 0)),
        (2, sp.Rational(1, 2), (0, 0, 0, 0, 0)),
        (1, 1, (1, 2, 1, 0, 0)),
    )
    dimensions = (1, 2, 1, 1, 1)
    for a, b, expected in samples:
        a, b = sp.sympify(a), sp.sympify(b)
        value = sp.simplify(a + 1 / a + b + 1 / b - 1)
        d1 = sp.Matrix([[a - 1, b - 1]])
        d2 = sp.Matrix([[1 - b], [a - 1]])
        assert (d1 * d2).applyfunc(sp.simplify) == sp.zeros(1, 1)
        for power in (1, 2, 3):
            d4 = sp.Matrix([[value**power]])
            ranks = (0, d1.rank(), d2.rank(), 0, d4.rank(), 0)
            betti = tuple(n - ranks[k] - ranks[k + 1] for k, n in enumerate(dimensions))
            assert betti == expected, (a, b, power, betti)
    print("PASS  Curve, curvature, filling orders 1–3, and twisted Betti tables")


def check_chain_homotopy():
    t1, t2 = sp.symbols("t1 t2", nonzero=True)
    value = t1 + 1 / t1 + t2 + 1 / t2 - 1
    left = sp.Matrix([[1, t1], [0, 1]])
    right = sp.Matrix([[1, 0], [t2, 1]])
    inclusion = sp.Matrix([1, 0])
    projection = inclusion.T
    added_pair = sp.diag(0, 1)
    f0, f1 = left * inclusion, right.inv() * inclusion
    g0, g1 = projection * left.inv(), projection * right
    homotopy = -right.inv() * added_pair * left.inv()
    d = sp.Matrix([[value]])
    stabilized = left * sp.diag(value, 1) * right

    identities = (
        stabilized * f1 - f0 * d,
        d * g1 - g0 * stabilized,
        g0 * f0 - sp.eye(1),
        g1 * f1 - sp.eye(1),
        f0 * g0 - sp.eye(2) - stabilized * homotopy,
        f1 * g1 - sp.eye(2) - homotopy * stabilized,
    )
    for identity in identities:
        assert identity.applyfunc(sp.simplify) == sp.zeros(*identity.shape)

    matrices_at = sp.lambdify((t1, t2), (stabilized, f1, g0, homotopy), "numpy")
    samples = [(1 / 3, 0, True), (0, 0, False), (1 / 2, 1 / 2, False)]
    samples += [(1 / 3 + delta, 0, False) for delta in np.geomspace(1e-7, 0.03, 20)]
    samples += [(float(u), float(v), False) for u, v in np.random.default_rng(6).random((32, 2))]
    for u, v, on_curve in samples:
        a, b = np.exp(2j * np.pi * np.array([u, v]))
        matrix, f_at, g_at, h_at = matrices_at(a, b)
        singular_values = np.linalg.svd(matrix, compute_uv=False)
        rank = 1 if on_curve else 2
        original = 0.0 if on_curve else 1 / abs(a + 1 / a + b + 1 / b - 1)
        changed = 1 / singular_values[rank - 1]
        # The evaluated shears and their inverses have norm at most two.
        assert original <= 4 * changed + 1e-10
        assert changed <= (np.linalg.norm(f_at) * np.linalg.norm(g_at) * original
                           + np.linalg.norm(h_at, ord=2)) * (1 + 1e-9)
        assert (1 + original) / 5 <= 1 + changed <= 5 * (1 + original)
    print("PASS  Chain maps, chain homotopies, and uniform comparison by a factor of five")


def interval_pieces(prime, center, half_width):
    indices = np.arange(-1, prime + 1)
    left = np.maximum(0, (indices + center - half_width) / prime)
    right = np.minimum(1, (indices + center + half_width) / prime)
    keep = right > left
    return left[keep], right[keep]


def intersection_length(first, second):
    left = np.maximum(first[0][:, None], second[0])
    right = np.minimum(first[1][:, None], second[1])
    return np.maximum(0, right - left).sum()


def check_prime_covariance():
    primes = list(sp.primerange(2, 55))
    for dimension in (1, 2, 3):
        max_fraction = 0.0
        for amplitude, phase in ((0.22, math.sqrt(2)), (0.43, math.sqrt(3)), (0.31, 0.013)):
            half_widths = {p: amplitude * p ** (-0.8 / dimension) for p in primes}
            intervals = {}
            for p in primes:
                centers = (phase * p**2 * np.arange(1, dimension + 1)) % 1
                intervals[p] = [interval_pieces(p, center, half_widths[p]) for center in centers]
                for left, right in intervals[p]:
                    assert np.isclose((right - left).sum(), 2 * half_widths[p], atol=1e-13)
            for i, p in enumerate(primes):
                for ell in primes[i + 1:]:
                    joint = [intersection_length(a, b)
                             for a, b in zip(intervals[p], intervals[ell])]
                    product = 4 * half_widths[p] * half_widths[ell]
                    assert max(abs(value - product) for value in joint) <= 1 / (3 * p * ell) + 1e-13
                    covariance = abs(math.prod(joint) - product**dimension)
                    bound = dimension / (3 * p * ell)
                    assert covariance <= bound + 1e-13
                    max_fraction = max(max_fraction, covariance / bound)
        assert max_fraction > 0
        print(f"PASS  Prime covariance in dimension {dimension} (largest ratio {max_fraction:.3f})")


def fox_specialization(word, t):
    derivatives = [0, 0]
    exponent = 0
    for generator, sign in word:
        power = exponent if sign == 1 else exponent - 1
        derivatives[generator] += sign * t**power
        exponent += sign
    return sp.Matrix(derivatives).applyfunc(sp.expand), exponent


def check_fox_and_mahler():
    t, s = sp.symbols("t s")
    knots = (
        ("3_1", 3, 1, t**2 - t + 1, 0.0),
        ("4_1", 5, 3, 3 - t - 1 / t, math.log((3 + math.sqrt(5)) / 2)),
        ("5_2", 7, 3, 2 * t**2 - 3 * t + 2, math.log(2)),
    )
    for name, numerator, denominator, polynomial, _ in knots:
        word = [((j - 1) % 2, (-1) ** (j * denominator // numerator))
                for j in range(1, numerator)]
        inverse_word = [(generator, -sign) for generator, sign in reversed(word)]
        derivative, total = fox_specialization(word + [(0, 1)] + inverse_word + [(1, -1)], t)
        word_derivative, exponent = fox_specialization(word, t)
        assert total == 0
        assert derivative == sp.Matrix([polynomial, -polynomial])
        assert sp.expand((1 - t) * word_derivative[0] + t**exponent) == polynomial
        boundary = sp.Matrix([[t - 1, t - 1]]) * derivative
        assert boundary.applyfunc(sp.expand) == sp.zeros(1, 1)
        assert polynomial.subs(t, 1) == 1
        for z in (1j, -1, np.exp(2j * np.pi * 0.39)):
            f_value = complex(polynomial.subs(t, z))
            sigma0 = np.linalg.svd([[z - 1, z - 1]], compute_uv=False)[0]
            sigma1 = np.linalg.svd([[f_value], [-f_value]], compute_uv=False)[0]
            assert np.isclose(sigma1 / sigma0, abs(f_value) / abs(z - 1)), name

    trefoil, figure_eight, three_twist = [knot[3] for knot in knots]
    assert sp.rem(t**6 - 1, trefoil, t) == 0
    for proper_divisor in (1, 2, 3):
        assert sp.gcd(t**proper_divisor - 1, trefoil) == 1
    assert sp.expand(t * figure_eight) == -(t**2 - 3 * t + 1)
    assert sp.discriminant(three_twist, t) == -7
    for sign in (-1, 1):
        root = (3 + sign * sp.I * sp.sqrt(7)) / 4
        assert sp.simplify(three_twist.subs(t, root)) == 0
        assert sp.simplify(root * sp.conjugate(root)) == 1
    assert sp.Poly(three_twist, t).is_irreducible
    assert sp.Poly(three_twist, t).monic().all_coeffs()[1] == -sp.Rational(3, 2)
    print("PASS  Exact Fox derivatives, Alexander polynomials, roots, and filling ratios")

    lehmer = t**10 + t**9 - t**7 - t**6 - t**5 - t**4 - t**3 + t + 1
    reciprocal = s**5 + s**4 - 5 * s**3 - 5 * s**2 + 4 * s + 3
    assert sp.expand(t**5 * reciprocal.subs(s, t + 1 / t)) == lehmer
    reduced = sp.Poly(reciprocal, s)
    assert reduced.count_roots(-2, 2) == 4
    assert reduced.count_roots(2, sp.oo) == 1
    assert sp.Poly(lehmer, t).is_irreducible
    real_root = sp.nsolve(lehmer, t, 1.18, prec=40)
    assert 1.17 < float(real_root) < 1.18

    rotation = (math.sqrt(5) - 1) / 2
    orbit = np.exp(2j * np.pi * np.remainder(rotation * np.arange(1, 200001), 1))
    denominator_log = np.log(abs(orbit - 1))
    assert np.isfinite(denominator_log).all()
    assert abs(denominator_log.mean()) < 1e-4
    for name, polynomial, target in [
        *((knot[0], knot[3], knot[4]) for knot in knots),
        ("Lehmer", lehmer, float(sp.log(real_root))),
    ]:
        numerator_log = np.log(abs(sp.lambdify(t, polynomial, "numpy")(orbit)))
        torsion_log = numerator_log - denominator_log
        assert np.isfinite(torsion_log).all()
        assert abs(numerator_log.mean() - target) < 1e-4, (name, numerator_log.mean(), target)
        assert abs(torsion_log.mean() - target) < 1e-4, (name, torsion_log.mean(), target)
        print(f"PASS  {name} Cesàro averages (numerator {numerator_log.mean():.6f}, "
              f"torsion {torsion_log.mean():.6f}, Mahler {target:.6f})")


def check_liouville():
    first_exponent = 1
    second_exponent = 10 ** (3 * first_exponent)
    q = 10**first_exponent
    decimal_prefix = sp.Rational(1, q) + sp.Rational(1, 10**second_exponent)
    assert q * decimal_prefix - 1 == sp.Rational(q, 10**second_exponent)

    for exponent in (first_exponent, second_exponent):
        q = 10**exponent
        next_exponent = q**3
        # This integer bound gives 4*pi*q*10**(-next_exponent) < exp(-q**2).
        assert next_exponent >= q**2 + exponent + 2

    q = 10**first_exponent
    fractions = np.array([float((k * decimal_prefix) % 1) for k in range(1, q)])
    distances = np.abs(np.exp(2j * np.pi * fractions) - 1)
    numerator = 3 - 2 * np.cos(2 * np.pi * fractions)
    other_terms = np.log(numerator / distances)
    assert np.all(other_terms >= -math.log(2))
    # Work in logarithms at the close return to avoid floating-point underflow.
    deep_term_bound = (second_exponent - first_exponent) * math.log(10) - math.log(4 * math.pi)
    assert deep_term_bound > q**2
    assert (deep_term_bound + other_terms.sum()) / q > q - math.log(2)
    print("PASS  Figure-eight Liouville construction and lower bound for the Cesàro means")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O so that assertions are enabled.")
    check_curve_and_betti()
    check_chain_homotopy()
    check_prime_covariance()
    check_fox_and_mahler()
    check_liouville()
    print("100% PASS — all finite symbolic checks and numerical diagnostics passed.")
