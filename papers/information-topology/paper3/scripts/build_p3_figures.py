#!/usr/bin/env python3
"""Generate deterministic figures for Information Topology Paper III.

Outputs into papers/information-topology/paper3/figures/ (figure numbers as in the PDF):
  Fig. 2  p3_congruence_growth.pdf     (a) g(N) for N <= 2000 against N^(-4/3), 4 pi^2 N^(-2), N^(-7/3);
                                       (b) 5_2 knot Fill_1(Y_N) with its running record levels.
  Fig. 3  p3_chord_geometry.pdf        (a) the oval G = 0 with all 20 torsion zeros (orders 3, 10, 12);
                                       (b) N^(7/3)|G| along convergent chords at (1/10, 3/10) and (1/4, 1/6).
  Fig. 5  p3_3d_anisotropic_bulge.pdf  clipped landscape of ln(1 + 1/sigma) for the (G^2, GH) complex:
                                       3D relief on a ray mesh with nodes on G = 0, map, and local zoom.
  Fig. 6  p3_phase_transition.pdf      (a) Hausdorff dimension curves (l = 2, l = 3, isotropic X_1);
                                       (b) the shell threshold D_alpha(theta).
Figures 1 and 4 are built by build_p3_extra_figures.py.

The computed numbers and prescribed values in CAPTION are checked by assertions; they are selected checks, not
a proof of every caption statement. Fig. 2(a) plots every level 2 <= N <= 2000, and the full level sequence is
asserted. The cap in Fig. 3(b) is the largest value found by verify_p3_congruence.chord_scan().
The files carry no creation date, so a rebuild with the same library versions gives the same bytes.
Run without -O:  ~/mamba/envs/arithscope/bin/python -B scripts/build_p3_figures.py [--preview DIR]
"""
import math
import sys
from fractions import Fraction as Fr
from pathlib import Path

if not __debug__:
    sys.exit("Run without -O.")

import numpy as np
import mpmath as mp
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib import cm  # noqa: E402
from mpl_toolkits.mplot3d import Axes3D  # noqa: E402,F401

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import verify_p3_congruence as vc  # noqa: E402

mp.mp.dps = 80

OUT_DIR = HERE.parent / "figures"
OUT_DIR.mkdir(parents=True, exist_ok=True)
PDF_META = {"CreationDate": None, "ModDate": None}
# Optional PNG previews for visual checks: pass --preview DIR (kept out of the repository).
PREVIEW = Path(sys.argv[sys.argv.index("--preview") + 1]) if "--preview" in sys.argv else None


def save(fig, name):
    fig.savefig(OUT_DIR / name, metadata=PDF_META)
    if PREVIEW is not None:
        PREVIEW.mkdir(parents=True, exist_ok=True)
        fig.savefig(PREVIEW / name.replace(".pdf", ".png"), dpi=170)


# Consistent publication typography
plt.rcParams.update({
    "font.family": "serif",
    "font.size": 9.5,
    "axes.titlesize": 10.5,
    "axes.labelsize": 9.5,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "legend.fontsize": 8.0,
    "axes.linewidth": 0.8,
    "savefig.bbox": "tight",
    "savefig.pad_inches": 0.06,
})

NAVY = "#1B3A5C"
TEAL = "#1F7A7A"
CRIMSON = "#A62C2B"
AMBER = "#B86B11"
SLATE = "#5C6B73"

# Numbers quoted in the captions of Figures 2, 3, 5 and 6; each one enters an assertion below.
CAPTION = {
    "g_range": (2, 2000),          # Fig. 2(a): 2 <= N <= 2000, every level plotted
    "small_levels": {2: 1, 3: 3},  # Fig. 2(a): g(2) = 1 and the minimum g(3) = 3
    "record_N": 1249,              # Fig. 2(a): record level
    "record_exp": 2.844,           # Fig. 2(a): -log g(N) / log N at the record, three decimals
    "tangent_env": 4 * math.pi**2, # Fig. 2(a): 3 | N envelope 4 pi^2 N^-2
    "record_not_convergent": 17,   # Fig. 2(b): a running record level that is not a convergent denominator
    "between_convergents": (9, 26),
    "zeros_by_order": {3: 4, 10: 8, 12: 8},   # Fig. 3(a)
    "chord_logN_max": 26,          # Fig. 3(b): N_j < 10^26 (caption: up to about 10^25)
    "chord_cap": 46.734,           # Fig. 3(b): largest value of the verifier's chord scan, three decimals
    "chords_checked": 608,         # Fig. 3(b): chords in that scan
    "verifier_cap": 50,            # Fig. 3(b): cap asserted by the verifier
    "clip": 6.2,                   # Fig. 5: height clip
    "floor": 1e-12,                # Fig. 5: denominator floor
    "sigma_levels": (0.002, 0.015, 0.08),     # Fig. 5(c)
    "transitions_l2": (Fr(4, 3), Fr(3)),      # Fig. 6(a)
    "transitions_l3": (Fr(3, 2), Fr(5)),      # Fig. 6(a)
    "dim_at_3": Fr(3, 2),                     # Fig. 6(a)
    "alphas_b": (2.0, 3.0, 5.0),              # Fig. 6(b)
}


def compute_g_values(Nmin: int = 2, Nmax: int = 2000):
    """g(N) for every level Nmin <= N <= Nmax, by full enumeration of the half grid.

    G depends only on (|a|, |b|) mod N, so 0 <= a, b <= N // 2 covers T^2[N]. The exact zeros are the
    classified torsion zeros vc.ZEROS (the Mann classification of Section 3); they are removed by exact rational membership, and
    every other value must stay well away from 0 in double precision. No level is skipped.
    """
    Ns = []
    gs = []
    for N in range(Nmin, Nmax + 1):
        a = np.arange(0, N // 2 + 1)
        ca = 2.0 * np.cos(2.0 * np.pi * a / N)
        vals = np.abs(ca[:, None] + ca[None, :] - 1.0)
        zero = np.zeros_like(vals, dtype=bool)
        for (u, v) in vc.ZEROS:
            if (u * N).denominator == 1 and (v * N).denominator == 1:
                au, bv = int(u * N), int(v * N)
                if au <= N // 2 and bv <= N // 2:
                    zero[au, bv] = True
        assert np.all(vals[zero] < 1e-12), N                # the classified zeros are zeros
        rest = vals[~zero]
        assert rest.size > 0 and rest.min() > 1e-11, N      # no other value is a numerical zero
        ia, ib = np.unravel_index(np.argmin(np.where(zero, np.inf, vals)), vals.shape)
        gN = abs(2 * mp.cos(2 * mp.pi * int(ia) / N) + 2 * mp.cos(2 * mp.pi * int(ib) / N) - 1)
        assert abs(float(gN) / rest.min() - 1) < 1e-6, N
        Ns.append(N)
        gs.append(float(gN))
    return np.array(Ns, dtype=float), np.array(gs, dtype=float)


def convergent_denominators(x, n):
    qs, q0, q1, y = [], 1, 0, mp.mpf(x)   # q_{-2} = 1, q_{-1} = 0
    for _ in range(n):
        a = int(mp.floor(y))
        q0, q1 = q1, a * q1 + q0
        qs.append(q1)
        y = 1 / (y - a)
    return qs


def fig1_congruence_growth():
    lo, hi = CAPTION["g_range"]
    Ns, gs = compute_g_values(lo, hi)
    # the full level sequence lo, lo + 1, ..., hi, with g(N) > 0 at every level
    assert Ns.astype(int).tolist() == list(range(lo, hi + 1)) and np.all(gs > 0)
    # small levels by brute force over the whole grid: g(2) = 1 (values 3, -1, -5), g(3) = 3 (values 3, 0, -3)
    for N, expected in CAPTION["small_levels"].items():
        grid = (2 * mp.cos(2 * mp.pi * x / N) + 2 * mp.cos(2 * mp.pi * y / N) - 1 for x in range(N) for y in range(N))
        brute = min(abs(v) for v in grid if abs(v) > mp.mpf(10) ** -40)
        assert abs(brute - expected) < mp.mpf(10) ** -40 and abs(gs[N - lo] - expected) < 1e-12, (N, gs[N - lo])
    mod3 = (Ns.astype(int) % 3 == 0)
    # 3 | N: g(N) <= |G(1/3, 1/N)| = 4 sin^2(pi/N) <= 4 pi^2 / N^2
    assert np.all(gs[mod3] <= CAPTION["tangent_env"] / Ns[mod3] ** 2 * (1 + 1e-9))
    expo = -np.log(gs) / np.log(Ns)
    rec = int(np.argmax(expo))
    assert int(Ns[rec]) == CAPTION["record_N"] and round(float(expo[rec]), 3) == CAPTION["record_exp"]
    # the plotted value at the record agrees with the verifier's exact evaluation
    g_exact, _ = vc.g_of_N(CAPTION["record_N"])
    assert abs(float(g_exact) / gs[rec] - 1) < 1e-6

    # 5_2 knot Fill_1(Y_N) = max_{a in Z/N} 1/(sqrt(2) |2t^2 - 3t + 2|), |2t^2 - 3t + 2| = |4 cos(2 pi a/N) - 3|
    N52 = np.arange(2, 2001)
    fill52 = np.empty(len(N52), dtype=float)
    for i, N in enumerate(N52):
        a = np.arange(0, N // 2 + 1)
        vals = np.abs(4.0 * np.cos(2.0 * np.pi * a / N) - 3.0)
        fill52[i] = 1.0 / (math.sqrt(2.0) * float(vals.min()))
    rec_x, rec_y = [], []
    best = 0.0
    for n_val, f_val in zip(N52, fill52):
        if f_val > best:
            best = f_val
            rec_x.append(int(n_val))
            rec_y.append(f_val)
    theta = mp.acos(mp.mpf(3) / 4) / (2 * mp.pi)
    dens = convergent_denominators(theta, 12)
    r17 = CAPTION["record_not_convergent"]
    q_lo, q_hi = CAPTION["between_convergents"]
    assert r17 in rec_x and r17 not in dens
    assert q_lo in dens and q_hi in dens and dens.index(q_hi) == dens.index(q_lo) + 1 and q_lo < r17 < q_hi
    # convergent denominators: Fill_1 >= a N^2 there (||q theta|| < 1/q); check N^-2 Fill_1 stays bounded below
    dq = [q for q in dens if 2 <= q <= 2000]
    assert min(fill52[q - 2] / q**2 for q in dq) > 0.05

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.1))

    # Panel (a): two groups with two cues (tone and marker)
    ax1.loglog(Ns[~mod3], gs[~mod3], ".", color=SLATE, ms=2.1, alpha=0.55, label=r"$3 \nmid N$ (dots)")
    ax1.loglog(Ns[mod3], gs[mod3], "x", color=NAVY, ms=2.6, mew=0.7, alpha=0.9, label=r"$3 \mid N$ (crosses)")
    nx = np.logspace(np.log10(10), np.log10(2000), 200)
    ax1.loglog(nx, 9.55 * nx ** (-4.0 / 3.0), "--", color=AMBER, lw=1.4, label=r"$C N^{-4/3}$ (every large $N$)")
    ax1.loglog(nx, CAPTION["tangent_env"] * nx ** (-2.0), "-", color=TEAL, lw=1.4, label=r"$4\pi^2 N^{-2}$ ($3 \mid N$ upper)")
    ax1.loglog(nx, 35.0 * nx ** (-7.0 / 3.0), "-.", color=CRIMSON, lw=1.4, label=r"$C' N^{-7/3}$ (chord slope)")
    ax1.scatter([CAPTION["record_N"]], [gs[rec]], color=CRIMSON, s=36, zorder=6)
    ax1.annotate(
        r"$N=%d$ ($\mathrm{exp}=%.3f$)" % (CAPTION["record_N"], CAPTION["record_exp"]),
        xy=(CAPTION["record_N"], gs[rec]),
        xytext=(150, gs[rec] * 1.4),
        arrowprops=dict(arrowstyle="->", color=CRIMSON, lw=0.9),
        fontsize=8.0, color=CRIMSON,
    )
    ax1.set_xlabel(r"Congruence level $N$")
    ax1.set_ylabel(r"$g(N) = \mathrm{Fill}_3(X_{1,N})^{-1}$")
    ax1.set_title(r"(a) Curved oval $G=0$: $g(N)$ for $N \leq 2000$")
    ax1.set_xlim(1.8, 2300)
    ax1.set_ylim(5e-10, 5.0)
    # the axes show every plotted level and value
    assert ax1.get_xlim()[0] < lo and ax1.get_xlim()[1] > hi
    assert ax1.get_ylim()[0] < gs.min() and ax1.get_ylim()[1] > gs.max()
    ax1.grid(True, which="major", ls=":", lw=0.5, alpha=0.6)
    ax1.legend(loc="lower left", frameon=True, framealpha=0.92)

    # Panel (b)
    ax2.loglog(N52, fill52, ".", color=NAVY, ms=2.0, alpha=0.65, label=r"$\mathrm{Fill}_1(Y_N)$ for $5_2$")
    ax2.loglog(rec_x, rec_y, "o-", color=CRIMSON, ms=3.2, lw=1.0, label=r"Running record levels")
    nx2 = np.logspace(np.log10(4), np.log10(2000), 200)
    ax2.loglog(nx2, 0.14 * nx2, "--", color=TEAL, lw=1.3, label=r"$\Theta(N)$ ($\liminf$ exponent $1$)")
    ax2.loglog(nx2, 0.09 * nx2**2, "-.", color=AMBER, lw=1.3, label=r"$\Theta(N^2)$ (Dirichlet lower $\limsup$)")
    ax2.set_xlabel(r"Cyclic cover level $N$")
    ax2.set_ylabel(r"$\mathrm{Fill}_1(Y_N)$")
    ax2.set_title(r"(b) $d=1$ oscillation: $5_2$ knot ($\Delta = 2t^2 - 3t + 2$)")
    ax2.set_xlim(3, 2300)
    ax2.grid(True, which="major", ls=":", lw=0.5, alpha=0.6)
    ax2.legend(loc="upper left", frameon=True, framealpha=0.92)

    fig.tight_layout()
    save(fig, "p3_congruence_growth.pdf")
    plt.close(fig)
    print("Wrote p3_congruence_growth.pdf  (record N=%d, exponent %.4f; record 17 not a convergent)"
          % (CAPTION["record_N"], float(expo[rec])))


def fig2_chord_geometry():
    scan = vc.chord_scan()
    mp.mp.dps = 80
    assert scan["allok"] and scan["nchords"] == CAPTION["chords_checked"]
    cap = float(scan["worst"])
    assert round(cap, 3) == CAPTION["chord_cap"] and cap <= CAPTION["verifier_cap"]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.2))

    # Panel (a): Oval G = 0 on [-0.5, 0.5]^2 with all 20 torsion zeros
    xs = np.linspace(-0.5, 0.5, 600)
    ys = np.linspace(-0.5, 0.5, 600)
    X, Y = np.meshgrid(xs, ys)
    Z = 2.0 * np.cos(2.0 * np.pi * X) + 2.0 * np.cos(2.0 * np.pi * Y) - 1.0
    ax1.contour(X, Y, Z, levels=[0.0], colors=[NAVY], linewidths=2.0)

    ord3 = [(1/3, 0), (-1/3, 0), (0, 1/3), (0, -1/3)]
    ord10 = [(s1*0.1, s2*0.3) for s1 in (-1, 1) for s2 in (-1, 1)] + \
            [(s1*0.3, s2*0.1) for s1 in (-1, 1) for s2 in (-1, 1)]
    ord12 = [(s1/4, s2/6) for s1 in (-1, 1) for s2 in (-1, 1)] + \
            [(s1/6, s2/4) for s1 in (-1, 1) for s2 in (-1, 1)]
    for pts, n0 in ((ord3, 3), (ord10, 10), (ord12, 12)):
        assert len(set(pts)) == CAPTION["zeros_by_order"][n0]
        for p in pts:
            fp = (Fr(p[0]).limit_denominator(12) % 1, Fr(p[1]).limit_denominator(12) % 1)
            assert fp in vc.ZEROS and vc.frac_order(fp) == n0
    assert sum(CAPTION["zeros_by_order"].values()) == len(vc.ZEROS) == 20

    ax1.scatter([p[0] for p in ord3], [p[1] for p in ord3], c=TEAL, s=52, marker="s", zorder=5, label=r"Order $3$ ($4$ pts, rational tangent)")
    ax1.scatter([p[0] for p in ord10], [p[1] for p in ord10], c=CRIMSON, s=55, marker="o", zorder=6, label=r"Order $10$ ($8$ pts, slope $\pm 1/\varphi, \pm\varphi$)")
    ax1.scatter([p[0] for p in ord12], [p[1] for p in ord12], c=AMBER, s=46, marker="^", zorder=5, label=r"Order $12$ ($8$ pts, slope $\pm 2/\sqrt{3}, \pm\sqrt{3}/2$)")

    ax1.plot([1/3, 1/3], [-0.18, 0.18], "--", color=TEAL, lw=1.1)
    phi = (1.0 + math.sqrt(5.0)) / 2.0
    dx = np.linspace(-0.16, 0.16, 50)
    ax1.plot(0.1 + dx, 0.3 - dx / phi, "--", color=CRIMSON, lw=1.2)
    ax1.annotate(r"$(1/10, 3/10)$", xy=(0.1, 0.3), xytext=(0.17, 0.38),
                 arrowprops=dict(arrowstyle="->", color=CRIMSON, lw=0.8), fontsize=8.0, color=CRIMSON)
    ax1.annotate(r"$(1/3, 0)$", xy=(1/3, 0), xytext=(0.24, -0.22),
                 arrowprops=dict(arrowstyle="->", color=TEAL, lw=0.8), fontsize=8.0, color=TEAL)
    ax1.set_aspect("equal")
    ax1.set_xlim(-0.50, 0.50)
    ax1.set_ylim(-0.62, 0.48)
    ax1.set_xlabel(r"$y_1$")
    ax1.set_ylabel(r"$y_2$")
    ax1.set_title(r"(a) All $20$ torsion zeros of $G(y)=0$ (Mann's theorem)")
    ax1.grid(True, ls=":", lw=0.5, alpha=0.6)
    ax1.legend(loc="lower center", fontsize=7.2, frameon=True, framealpha=0.95)

    # Panel (b): Golden and order-12 chords N^(7/3) |G| against log10 N
    fibs = [0, 1]
    for _ in range(55):
        fibs.append(fibs[-1] + fibs[-2])
    pi = mp.pi
    phi_mp = (mp.mpf(1) + mp.sqrt(5)) / 2
    c_lin = 2 * pi * mp.sin(pi / 5) / 5
    c_quad = pi**2 * (phi_mp + 2) / 50

    logN_gold, scaled_gold = [], []
    for k in range(3, 18):
        q = fibs[2 * k]
        p = -fibs[2 * k + 1]
        M_approx = (c_quad * q**2) / (c_lin * phi_mp**(-2 * k))

        def F_M(M_val):
            return 2 * mp.cos(2 * pi * (M_val + p) / (10 * M_val)) + 2 * mp.cos(2 * pi * (3 * M_val + q) / (10 * M_val)) - 1
        M_star = mp.findroot(F_M, M_approx)
        M_int = int(mp.nint(M_star))
        val = abs(F_M(mp.mpf(M_int)))
        N = 10 * M_int
        assert val > 0
        logN_gold.append(float(mp.log10(N)))
        scaled_gold.append(float(val * (mp.mpf(N) ** (mp.mpf(7) / 3))))

    cf = []
    x = mp.sqrt(3) / 2
    for _ in range(28):
        a0 = int(mp.floor(x))
        cf.append(a0)
        x = 1 / (x - a0)
    ps, qs = [0, 1], [1, 0]
    for a0 in cf:
        ps.append(a0 * ps[-1] + ps[-2])
        qs.append(a0 * qs[-1] + qs[-2])
    logN_12, scaled_12 = [], []
    for idx in range(5, 25):
        pj, qj = ps[idx], qs[idx]
        # At (1/4, 1/6): L(u, v) = -4 pi (u + (sqrt(3)/2) v), Q(u, v) = -2 pi^2 v^2 < 0; need L > 0.
        u, v = -pj, qj
        if u + (mp.sqrt(3) / 2) * v > 0:
            u, v = -u, -v
        Lval = -4 * pi * (u + (mp.sqrt(3) / 2) * v)
        Qval = -2 * pi**2 * v**2
        s0 = -Lval / Qval

        def F_12(s):
            return 2 * mp.cos(2 * pi * (mp.mpf(1)/4 + s * u)) + 2 * mp.cos(2 * pi * (mp.mpf(1)/6 + s * v)) - 1
        s_star = mp.findroot(F_12, s0)
        M_int = int(mp.nint(1 / (12 * s_star)))
        N = 12 * M_int
        val = abs(F_12(mp.mpf(1) / N))
        if val > 0 and float(mp.log10(N)) <= 26.0:
            logN_12.append(float(mp.log10(N)))
            scaled_12.append(float(val * (mp.mpf(N) ** (mp.mpf(7) / 3))))

    allvals = scaled_gold + scaled_12
    assert min(allvals) > 0 and max(allvals) < cap
    assert 25 < max(logN_gold + logN_12) < CAPTION["chord_logN_max"]

    ax2.plot(logN_gold, scaled_gold, "o-", color=CRIMSON, ms=4.5, lw=1.1, label=r"$(1/10, 3/10)$ Fibonacci chords")
    ax2.plot(logN_12, scaled_12, "^--", color=AMBER, ms=4.5, lw=1.0, label=r"$(1/4, 1/6)$ $\sqrt{3}/2$ chords")
    ax2.axhline(cap, color=NAVY, ls=":", lw=1.2,
                label=r"verifier maximum $%.3f$ over its $%d$ chords" % (CAPTION["chord_cap"], CAPTION["chords_checked"]))
    ax2.set_xlabel(r"$\log_{10} N_j$")
    ax2.set_ylabel(r"$N_j^{7/3} |G(P + w_j / N_j)|$")
    ax2.set_title("(b) Curvature–tangent cancellation ($N_j < 10^{26}$)")
    ax2.set_ylim(0, 62)
    ax2.grid(True, ls=":", lw=0.5, alpha=0.6)
    ax2.legend(loc="upper left", fontsize=7.5, frameon=True, framealpha=0.94, ncol=1)

    fig.tight_layout()
    save(fig, "p3_chord_geometry.pdf")
    plt.close(fig)
    print("Wrote p3_chord_geometry.pdf  (verifier maximum %.6f over %d chords)" % (cap, scan["nchords"]))


def ray_mesh(n_ang=721):
    """Mesh of rays from the origin over [-1/2, 1/2]^2, with a node on G = 0 on every ray and nodes
    clustered geometrically on both sides of it, so that the clipped ridge along the oval is resolved."""
    phis = np.linspace(0.0, 2.0 * np.pi, n_ang)
    c, s = np.cos(phis), np.sin(phis)
    R = 0.5 / np.maximum(np.abs(c), np.abs(s))
    # G decreases along each ray inside the square; bisection for the root r*
    lo, hi = np.zeros_like(R), R.copy()
    for _ in range(80):
        mid = (lo + hi) / 2
        g = 2 * np.cos(2 * np.pi * mid * c) + 2 * np.cos(2 * np.pi * mid * s) - 1
        lo = np.where(g > 0, mid, lo)
        hi = np.where(g > 0, hi, mid)
    rstar = (lo + hi) / 2
    q = np.unique(np.concatenate([np.logspace(-6.5, -1.4, 46), np.linspace(0.05, 1.0, 24)]))
    inner = rstar[:, None] * (1.0 - q[::-1][None, :])            # from 0 up to just below r*
    outer = rstar[:, None] + (R - rstar)[:, None] * q[None, :]   # from just above r* out to the square
    rad = np.concatenate([inner, rstar[:, None], outer], axis=1)
    assert np.all(np.diff(rad, axis=1) > 0)
    return rad * c[:, None], rad * s[:, None], rstar


def landscape(y1, y2):
    G = 2.0 * np.cos(2.0 * np.pi * y1) + 2.0 * np.cos(2.0 * np.pi * y2) - 1.0
    H = 2.0 * np.cos(2.0 * np.pi * y1) + 1.0
    sigma = np.abs(G) * np.sqrt(G**2 + H**2)
    return np.minimum(np.log1p(1.0 / np.maximum(sigma, CAPTION["floor"])), CAPTION["clip"]), G


def fig3_anisotropic_bulge():
    cap = CAPTION["clip"]
    MX, MY, rstar = ray_mesh()
    ML, MG = landscape(MX, MY)
    # the node on the oval sits on the clipped plateau on every ray
    k_oval = (MX.shape[1] - 1) // 2
    assert np.all(np.abs(MG[:, k_oval]) < 1e-9) and np.all(ML[:, k_oval] == cap)
    # the plateau is resolved: on every ray at least three nodes are clipped
    assert np.all((ML == cap).sum(axis=1) >= 3)

    n = 801
    xs = np.linspace(-0.5, 0.5, n)
    X, Y = np.meshgrid(xs, xs)
    L, G = landscape(X, Y)

    fig = plt.figure(figsize=(12.6, 4.15))
    ax1 = fig.add_axes([0.005, 0.14, 0.285, 0.78], projection="3d")
    ax2 = fig.add_axes([0.415, 0.22, 0.22, 0.66])
    cax = fig.add_axes([0.415, 0.08, 0.22, 0.035])
    ax3 = fig.add_axes([0.725, 0.16, 0.26, 0.74])

    # Panel (a): 3D relief on the ray mesh (rasterized inside the vector PDF)
    surf = ax1.plot_surface(
        MX, MY, ML, cmap=cm.plasma, rstride=1, cstride=1,
        linewidth=0.0, antialiased=False, vmin=0.0, vmax=cap, shade=True
    )
    surf.set_rasterized(True)
    ax1.view_init(elev=34, azim=-50)
    ax1.set_xlabel(r"$y_1$", labelpad=4)
    ax1.set_ylabel(r"$y_2$", labelpad=4)
    ax1.set_zlabel(r"$\min\{%.1f,\ \ln(1+M)\}$" % cap, labelpad=3)
    ax1.set_title(r"(a) $(G^2, GH)$ 3D filling surface", pad=2)
    ax1.set_xlim(-0.5, 0.5)
    ax1.set_ylim(-0.5, 0.5)
    ax1.set_zlim(0, cap + 0.2)
    ax1.tick_params(labelsize=7.8)

    # Panel (b): map
    im = ax2.imshow(L, origin="lower", extent=[-0.5, 0.5, -0.5, 0.5], cmap=cm.plasma, vmin=0.0, vmax=cap,
                    aspect="equal", interpolation="nearest")
    im.set_rasterized(True)
    ax2.contour(X, Y, G, levels=[0.0], colors=["white"], linewidths=0.95, linestyles="--")
    ax2.scatter([1/3, -1/3], [0, 0], c="#00E5FF", edgecolor="black", s=44, zorder=6, label=r"Bulges $(\pm 1/3, 0)$")
    ax2.set_xlabel(r"$y_1$")
    ax2.set_ylabel(r"$y_2$")
    ax2.set_title(r"(b) Oval collar and twin bulges", pad=6)
    ax2.legend(loc="lower center", fontsize=7.5, frameon=True, framealpha=0.92)

    cbar = fig.colorbar(im, cax=cax, orientation="horizontal")
    cbar.set_label(r"$\ln(1 + 1/\max(\sigma, 10^{-12}))$, clipped at $%.1f$" % cap, fontsize=8.3)
    cbar.ax.tick_params(labelsize=7.8)

    # Panel (c): zoom near (1/3, 0) with the sublevel sets {sigma <= level}
    lv = CAPTION["sigma_levels"]
    u = np.linspace(-0.075, 0.045, 420)
    v = np.linspace(-0.18, 0.18, 420)
    U, V = np.meshgrid(u, v)
    Y1 = 1.0 / 3.0 + U
    Gz = 2.0 * np.cos(2.0 * np.pi * Y1) + 2.0 * np.cos(2.0 * np.pi * V) - 1.0
    Hz = 2.0 * np.cos(2.0 * np.pi * Y1) + 1.0
    sig = np.abs(Gz) * np.sqrt(Gz**2 + Hz**2)
    for level in lv:
        assert np.any(sig <= level) and np.any(sig > level)
    ax3.contourf(U, V, sig, levels=[0, *lv], colors=[CRIMSON, AMBER, "#F4D06F"], alpha=0.84)
    ax3.contour(U, V, sig, levels=list(lv), colors=["#5B1413", "#6B3D08", NAVY], linewidths=0.9)
    ax3.contour(U, V, Gz, levels=[0.0], colors=["white"], linewidths=1.3)
    ax3.scatter([0], [0], c="#00E5FF", edgecolor="black", s=38, zorder=6)
    ax3.set_xlabel(r"$u = y_1 - 1/3$")
    ax3.set_ylabel(r"$v = y_2$")
    ax3.set_title(r"(c) Transition zoom ($\sigma \leq %g, %g, %g$)" % tuple(reversed(lv)), pad=6)
    ax3.grid(True, ls=":", lw=0.45, alpha=0.5)

    fig.savefig(OUT_DIR / "p3_3d_anisotropic_bulge.pdf", metadata=PDF_META, dpi=300)
    if PREVIEW is not None:
        PREVIEW.mkdir(parents=True, exist_ok=True)
        fig.savefig(PREVIEW / "p3_3d_anisotropic_bulge.png", dpi=170)
    plt.close(fig)
    print("Wrote p3_3d_anisotropic_bulge.pdf  (ray mesh %d x %d)" % MX.shape)


def fig4_phase_transition():
    def collar(a):
        return min(Fr(2), 1 + Fr(2) / (1 + a))

    def bulge(a, ell):
        # l = 2: (3 + a/4)/(1 + a/2); l = 3: (3 + a/3)/(1 + a/2); both capped at 2
        return min(Fr(2), (3 + a / (4 if ell == 2 else 3)) / (1 + a / 2))

    # exact transition points of the two anisotropic curves
    for ell, (t1, t2) in ((2, CAPTION["transitions_l2"]), (3, CAPTION["transitions_l3"])):
        assert bulge(t1, ell) == 2 and bulge(t1 - Fr(1, 10**6), ell) == 2
        assert bulge(t1 + Fr(1, 10**6), ell) < 2
        assert bulge(t2, ell) == collar(t2)
        assert bulge(t2 - Fr(1, 10**6), ell) > collar(t2 - Fr(1, 10**6))
        assert bulge(t2 + Fr(1, 10**6), ell) < collar(t2 + Fr(1, 10**6))
    assert collar(Fr(3)) == CAPTION["dim_at_3"] == bulge(Fr(3), 2)
    assert collar(Fr(1, 2)) == 2 and 1 + Fr(2) / (1 + Fr(1, 2)) > 2   # the isotropic cap min{2, .} is active

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.0))

    a = np.linspace(0.05, 8.0, 600)
    collar_v = np.minimum(2.0, 1.0 + 2.0 / (1.0 + a))
    bulge2 = np.minimum(2.0, (3.0 + a / 4.0) / (1.0 + a / 2.0))
    dim_l2 = np.maximum(collar_v, bulge2)
    bulge3 = np.minimum(2.0, (3.0 + a / 3.0) / (1.0 + a / 2.0))
    dim_l3 = np.maximum(collar_v, bulge3)

    ax1.plot(a, collar_v, "--", color=SLATE, lw=1.4, label=r"Isotropic oval $X_1$: $\min\{2, 1 + \frac{2}{1+\alpha}\}$")
    ax1.plot(a, dim_l2, "-", color=NAVY, lw=2.2, label=r"$(G^2, GH)$ ($\ell=2$): transitions at $\frac{4}{3}, 3$")
    ax1.plot(a, dim_l3, "-.", color=TEAL, lw=1.6, label=r"Finite-contact $\ell=3$: transitions at $\frac{3}{2}, 5$")
    ax1.scatter([4/3, 3.0], [2.0, 1.5], color=CRIMSON, s=42, zorder=6)
    ax1.annotate(r"$\alpha = 4/3$", xy=(4/3, 2.0), xytext=(1.55, 2.03), fontsize=8.2, color=CRIMSON)
    ax1.annotate(r"$\alpha = 3$ ($\dim=3/2$)", xy=(3.0, 1.5), xytext=(3.55, 1.58),
                 arrowprops=dict(arrowstyle="->", color=CRIMSON, lw=0.8), fontsize=8.2, color=CRIMSON)
    ax1.set_xlabel(r"Growth exponent $\alpha$")
    ax1.set_ylabel(r"Hausdorff dimension $\dim_{\mathrm{H}} E(C, \alpha)$")
    ax1.set_title(r"(a) Double phase transitions in curved anisotropic spectra")
    ax1.set_xlim(0, 8.0)
    ax1.set_ylim(1.15, 2.12)
    ax1.grid(True, ls=":", lw=0.5, alpha=0.6)
    ax1.legend(loc="lower left", fontsize=7.6, frameon=True, framealpha=0.92)

    for alpha_val, col, ls, lbl in [
        (2.0, CRIMSON, "-", r"$\alpha = 2 < 3$ (bulge $\theta=\alpha/4$ wins)"),
        (3.0, TEAL, "--", r"$\alpha = 3$ (flat crossover $D_3 \equiv 3/2$)"),
        (5.0, NAVY, "-.", r"$\alpha = 5 > 3$ (collar $\theta=0$ wins)"),
    ]:
        assert alpha_val in CAPTION["alphas_b"]
        th = np.linspace(0.0, alpha_val / 4.0, 200)
        Dth = (3.0 + alpha_val - 3.0 * th) / (1.0 + alpha_val - 2.0 * th)
        dD = np.diff(Dth)
        # sign of D'(theta) = (3 - alpha)/(1 + alpha - 2 theta)^2
        assert (np.all(dD > 0) if alpha_val < 3 else np.all(np.abs(dD) < 1e-12) if alpha_val == 3 else np.all(dD < 0))
        ax2.plot(th / (alpha_val / 4.0), Dth, ls=ls, color=col, lw=1.9, label=lbl)
        ax2.scatter([0.0, 1.0], [Dth[0], Dth[-1]], color=col, s=28, zorder=5)

    ax2.set_xlabel(r"Normalized transition scale $\theta / (\alpha / 4) \in [0, 1]$")
    ax2.set_ylabel(r"Shell threshold $D_\alpha(\theta) = \frac{3+\alpha-3\theta}{1+\alpha-2\theta}$")
    ax2.set_title(r"(b) Exact monotonicity across all transition scales")
    ax2.set_xlim(-0.04, 1.04)
    ax2.set_ylim(1.16, 1.94)
    ax2.grid(True, ls=":", lw=0.5, alpha=0.6)
    ax2.legend(loc="upper left", fontsize=7.6, frameon=True, framealpha=0.94)

    fig.tight_layout()
    save(fig, "p3_phase_transition.pdf")
    plt.close(fig)
    print("Wrote p3_phase_transition.pdf")


if __name__ == "__main__":
    fig1_congruence_growth()
    fig2_chord_geometry()
    fig3_anisotropic_bulge()
    fig4_phase_transition()
    print("All four Paper III figures of this script built; the CAPTION numbers are asserted.")
