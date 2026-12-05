#!/usr/bin/env python3
"""Build the two Paper III figures added after the first release.

Outputs into papers/information-topology/paper3/figures/:
  p3_820_cover_splitting.pdf  Section 2. Knot 8_20: singular values of D_2(y) around the circle (contact of
                              order 2 at y = +-1/6), and the 12 singular values of the 6-fold cyclic cover X_6,
                              where that contact has moved to the trivial character s = 0.
  p3_chord_window.pdf         Section 3. One convergent chord at the golden zero P = (1/10, 3/10):
                              N |G(P + w/N)| over the lattice window, and the profile G(P + s w) along the chord.

The computed numbers in CAPTION are recomputed here and checked by assertions; these are selected checks.
The range of Barber's Figure 7 is a quoted input, checked only to contain chord_N. The 8_20 boundary matrix is
built with the Fox-calculus helpers of verify_p3_spectral.py, so the figure uses the verified complex.
The band in the chord figure is the largest value of verify_p3_congruence.chord_scan() (608 chords).
The PDF files carry no creation date, so a rebuild with the same library versions gives the same bytes.
Run without -O:  ~/mamba/envs/arithscope/bin/python -B scripts/build_p3_extra_figures.py
"""
import math
import sys
from pathlib import Path

if not __debug__:
    sys.exit("Run without -O.")

import numpy as np
import mpmath as mp
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import verify_p3_spectral as vs  # noqa: E402
import verify_p3_congruence as vc  # noqa: E402

OUT_DIR = HERE.parent / "figures"
PDF_META = {"CreationDate": None, "ModDate": None}
# Optional PNG previews for visual checks: pass --preview DIR (kept out of the repository).
PREVIEW = Path(sys.argv[sys.argv.index("--preview") + 1]) if "--preview" in sys.argv else None


def preview(fig, name):
    if PREVIEW is not None:
        PREVIEW.mkdir(parents=True, exist_ok=True)
        fig.savefig(PREVIEW / name, dpi=170)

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
    "pdf.compression": 9,
})

NAVY = "#1B3A5C"
TEAL = "#1F7A7A"
CRIMSON = "#A62C2B"
AMBER = "#B86B11"
SLATE = "#5C6B73"

# Numbers quoted in the two captions; each one enters an assertion below (barber_range is quoted from Barber).
CAPTION = {
    "cover_degree": 6,           # six points y0 of T[6]
    "base_exponents": {1: [0, 2], 5: [0, 2], 0: [0, 0], 2: [0, 0], 3: [0, 0], 4: [0, 0]},  # y0 = k/6
    "cover_snf": [0] * 10 + [2, 2],
    "cover_sv_count": 12,
    "cover_rank_at_0": 10,
    "cover_shape": (18, 12),     # the direct SVD uses the 18 x 12 cover matrix
    "chord_N": 47240,
    "chord_w": (21, -13),
    "chord_scaled": 15.29,       # N^{7/3} |G(P + w/N)|, two decimals
    "chord_cap": 46.734,         # largest N^{7/3}|G| in verify_p3_congruence.chord_scan(), three decimals
    "verifier_cap": 50,          # cap asserted by verify_p3_congruence.py
    "barber_range": (46500, 48000),  # n-range of Barber's Figure 7 (chord z5(13/n, -21/n)); contains chord_N
    "chord_cuberoot": 36,        # N^{1/3}, rounded
    "window_radius": 148,        # lattice steps 0 < |w| <= 148 in panel (a)
    "window_points": 68776,      # lattice steps in panel (a)
    "above_ylim": 64567,         # of these, values N|G| above the upper axis limit 10^2 (not shown)
    "crossing": 24.7,            # |w| where the two Taylor terms cross
    "root_ratio": 1.0005,        # s*/s0
    "chords_checked": 608,       # chords run by verify_p3_congruence.chord_scan()
}


# --------------------------------------------------------------------------- Section 2: knot 8_20

def knot_820_D2():
    """Fox matrix D_2 of the 3-braid closure of s1^3 s2^-1 s1^-3 s2^-1 (as in verify_p3_spectral.py)."""
    n = 3
    gens = ["x0", "x1", "x2"]
    images = {g: [(g, 1)] for g in gens}
    braid = [(0, 1)] * 3 + [(1, -1)] + [(0, -1)] * 3 + [(1, -1)]
    for i, eps in braid:
        step = vs.artin(i, eps, n)
        images = {g: vs.apply_aut(step, images[g]) for g in gens}
    rels = [vs.free_reduce([(gens[i], -1)] + images[gens[i]]) for i in range(n - 1)]
    D1, D2 = vs.presentation_complex(gens, rels, {g: np.array([1]) for g in gens}, 1)
    assert vs.chain_ok(D1, D2)
    return D2


def base_sv(D2, y):
    return np.sort(np.linalg.svd(vs.mat_spec(D2, np.array([y])), compute_uv=False))[::-1]


def cover_matrix(D2, s, n=6):
    """D_2 of the n-fold cyclic cover at the cover character s (marking theta/n)."""
    rows, cols = len(D2), len(D2[0])
    M = np.zeros((rows * n, cols * n), dtype=complex)
    for i in range(rows):
        for j in range(cols):
            for (h,), c in D2[i][j].items():
                for g in range(n):
                    q, r = divmod(g + h, n)
                    M[i * n + r, j * n + g] += c * np.exp(2j * np.pi * q * s)
    return M


def slope_at(D2, y0, t1=1e-4, t2=1e-3):
    s1 = base_sv(D2, y0 + t1)[-1]
    s2 = base_sv(D2, y0 + t2)[-1]
    return math.log(s2 / s1) / math.log(t2 / t1)


def fig_820_cover():
    n = CAPTION["cover_degree"]
    D2 = knot_820_D2()

    # Exponents at the six points of T[6]: top exponent from the slope of the smallest singular value.
    for k, expected in CAPTION["base_exponents"].items():
        r = slope_at(D2, k / n)
        assert abs(r - max(expected)) < 0.01, (k, r)
        assert abs(slope_at(D2, k / n, -1e-4, -1e-3) - max(expected)) < 0.01
        # the larger singular value stays away from zero (exponent 0)
        assert base_sv(D2, k / n + 1e-4)[0] > 0.5

    # Twisted Fourier splitting: cover spectrum = union of the base spectra at y0 + s/6.
    for s in np.linspace(-0.5, 0.5, 41):
        a = np.sort(np.linalg.svd(cover_matrix(D2, s, n), compute_uv=False))
        b = np.sort(np.concatenate([base_sv(D2, k / n + s / n) for k in range(n)]))
        assert a.shape == (CAPTION["cover_sv_count"],)
        assert np.max(np.abs(a - b)) < 1e-12
    assert cover_matrix(D2, 0.0, n).shape == CAPTION["cover_shape"]
    assert np.linalg.matrix_rank(cover_matrix(D2, 0.0, n), tol=1e-9) == CAPTION["cover_rank_at_0"]
    # Two cover singular values vanish to order 2 at s = 0; the other ten stay positive.
    sv_small = np.sort(np.linalg.svd(cover_matrix(D2, 1e-4, n), compute_uv=False))
    sv_big = np.sort(np.linalg.svd(cover_matrix(D2, 1e-3, n), compute_uv=False))
    slopes = np.log(sv_big / sv_small) / math.log(10.0)
    assert np.all(np.abs(slopes[:2] - 2.0) < 0.01) and np.all(np.abs(slopes[2:]) < 0.01), slopes
    assert sorted(int(round(x)) for x in slopes) == CAPTION["cover_snf"]
    assert sorted(sum(CAPTION["base_exponents"].values(), [])) == CAPTION["cover_snf"]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.0))

    # (a) base complex X on the circle y in [-1/2, 1/2]
    ys = np.linspace(-0.5, 0.5, 4001)
    S = np.array([base_sv(D2, y) for y in ys])
    for k in (1, -1):
        ax1.axvspan(k / 6 - 1 / 12, k / 6 + 1 / 12, color=CRIMSON, alpha=0.07, lw=0)
    ax1.semilogy(ys, S[:, 0], "-", color=NAVY, lw=1.4, label=r"$\sigma_1(D_2(y))$")
    ax1.semilogy(ys, S[:, 1], "--", color=CRIMSON, lw=1.6, label=r"$\sigma_2(D_2(y))$")
    for k in range(-2, 4):
        y0 = k / 6
        if y0 > 0.5:
            continue
        ax1.axvline(y0, color=SLATE, ls=":", lw=0.8)
        ex = CAPTION["base_exponents"][k % 6]
        lab = r"$[%d,%d]$" % tuple(ex)
        ax1.text(y0, 6.0e1, lab, ha="center", va="bottom", fontsize=7.6,
                 color=CRIMSON if max(ex) == 2 else SLATE,
                 fontweight="bold" if max(ex) == 2 else "normal")
    ax1.set_xlim(-0.5, 0.5)
    ax1.set_ylim(1e-5, 4e2)
    ax1.set_xticks([k / 6 for k in range(-3, 4)])
    ax1.set_xticklabels([r"$-\frac{1}{2}$", r"$-\frac{1}{3}$", r"$-\frac{1}{6}$", r"$0$",
                         r"$\frac{1}{6}$", r"$\frac{1}{3}$", r"$\frac{1}{2}$"])
    ax1.set_xlabel(r"Character $y$ of the presentation complex $X$ (dotted: $\mathbb{T}[6]$)")
    ax1.set_ylabel(r"Singular value")
    ax1.set_title(r"(a) Knot $8_{20}$: exponents $[e_1,e_2]$ at $\mathbb{T}[6]$")
    ax1.grid(True, which="major", ls=":", lw=0.5, alpha=0.5)
    ax1.legend(loc="lower left", frameon=True, framealpha=0.94)

    # (b) cover X_6 at its own character s in [-1/2, 1/2]; branch k is the base at y = k/6 + s/6
    ss = np.linspace(-0.5, 0.5, 4001)
    first_other = True
    for k in range(n):
        B = np.array([base_sv(D2, k / n + s / n) for s in ss])
        dips = max(CAPTION["base_exponents"][k]) == 2
        for j in range(2):
            if dips and j == 1:
                lab = r"blocks $y_0=\pm\frac{1}{6}$" if k == 1 else None
                ax2.semilogy(ss, B[:, j], "-", color=CRIMSON, lw=1.7, label=lab)
            else:
                lab = r"other $10$ values" if first_other else None
                first_other = False
                ax2.semilogy(ss, B[:, j], "--", color=SLATE, lw=0.9, label=lab)
    # markers: direct SVD of the 18 x 12 cover matrix at a few characters
    sm = np.linspace(-0.45, 0.45, 13)
    for i, s in enumerate(sm):
        sv = np.linalg.svd(cover_matrix(D2, s, n), compute_uv=False)
        ax2.semilogy([s] * len(sv), sv, "o", mfc="none", mec=NAVY, ms=3.6, mew=0.8,
                     label=r"SVD of $D_2^{X_6}(s)$, $18\times 12$" if i == 0 else None)
    ax2.axvline(0.0, color=SLATE, ls=":", lw=0.8)
    ax2.set_xlim(-0.5, 0.5)
    ax2.set_ylim(1e-5, 4e2)
    ax2.set_xlabel(r"Character $s$ of the cover $X_6$ ($y = y_0 + s/6$)")
    ax2.set_ylabel(r"Singular value")
    ax2.set_title(r"(b) Cover $X_6$: exponents $[0]^{10}\sqcup[2,2]$ at $s=0$")
    ax2.grid(True, which="major", ls=":", lw=0.5, alpha=0.5)
    ax2.legend(loc="lower left", frameon=True, framealpha=0.94)

    fig.tight_layout()
    fig.savefig(OUT_DIR / "p3_820_cover_splitting.pdf", metadata=PDF_META)
    preview(fig, "p3_820_cover_splitting.png")
    plt.close(fig)
    print("Wrote p3_820_cover_splitting.pdf")


# --------------------------------------------------------------------------- Section 3: one chord

def fig_chord_window():
    scan = vc.chord_scan()
    assert scan["allok"] and scan["nchords"] == CAPTION["chords_checked"]
    assert round(float(scan["worst"]), 3) == CAPTION["chord_cap"] and scan["worst"] <= CAPTION["verifier_cap"]
    lo_b, hi_b = CAPTION["barber_range"]
    assert lo_b <= CAPTION["chord_N"] <= hi_b
    # Barber's chord z5(13/n, -21/n) is w = (-beta n, -alpha n) = (21, -13) in the coordinates of G
    assert CAPTION["chord_w"] == (21, -13)
    mp.mp.dps = 60
    pi = mp.pi
    P = (mp.mpf(1) / 10, mp.mpf(3) / 10)
    n0 = 10
    phi = (1 + mp.sqrt(5)) / 2

    def G(y1, y2):
        return 2 * mp.cos(2 * pi * y1) + 2 * mp.cos(2 * pi * y2) - 1

    g1 = -4 * pi * mp.sin(2 * pi * P[0])
    g2 = -4 * pi * mp.sin(2 * pi * P[1])
    h11 = -8 * pi**2 * mp.cos(2 * pi * P[0])
    h22 = -8 * pi**2 * mp.cos(2 * pi * P[1])
    assert abs(g2 / g1 - phi) < mp.mpf(10) ** -50          # tangent slope -1/phi

    def L(u, v):
        return g1 * u + g2 * v

    def Q(u, v):
        return (h11 * u * u + h22 * v * v) / 2

    # convergent chords w_j = +-(-p_j, q_j) of beta = phi, with L(w) Q(w) < 0 (proof of the chord theorem)
    F = [0, 1]
    for _ in range(40):
        F.append(F[-1] + F[-2])
    chords = []
    for k in range(3, 14):
        q, p = F[k], F[k + 1]
        u, v = -p, q
        if L(u, v) * Q(u, v) > 0:
            u, v = -u, -v
        Lw, Qw = L(u, v), Q(u, v)
        assert Lw * Qw < 0
        s0 = -Lw / Qw

        def f(s, u=u, v=v):
            return G(P[0] + s * u, P[1] + s * v)

        assert f(s0 / 2) * f(2 * s0) < 0                      # sign change on [s0/2, 2 s0]
        sstar = mp.findroot(f, s0)
        assert s0 / 2 < sstar < 2 * s0
        N = n0 * int(mp.nint(1 / (n0 * sstar)))
        val = abs(f(mp.mpf(1) / N))
        scaled = val * mp.mpf(N) ** (mp.mpf(7) / 3)
        assert N % n0 == 0 and 0 < scaled <= CAPTION["chord_cap"]
        chords.append(dict(u=u, v=v, L=Lw, Q=Qw, s0=s0, sstar=sstar, N=N, val=val, scaled=scaled, f=f))

    ch = [c for c in chords if (c["u"], c["v"]) == CAPTION["chord_w"]]
    assert len(ch) == 1
    ch = ch[0]
    N = ch["N"]
    assert N == CAPTION["chord_N"]
    assert round(float(ch["scaled"]), 2) == CAPTION["chord_scaled"]
    assert round(float(mp.cbrt(N))) == CAPTION["chord_cuberoot"]

    # ---- (a) lattice window: all w with 0 < |w| <= R
    R = 4 * int(math.ceil(N ** (1 / 3)))
    assert R == CAPTION["window_radius"]
    uu, vv = np.meshgrid(np.arange(-R, R + 1), np.arange(-R, R + 1))
    mask = (uu**2 + vv**2 <= R * R) & ((uu != 0) | (vv != 0))
    uu, vv = uu[mask].astype(float), vv[mask].astype(float)
    p1, p2 = 0.1, 0.3
    Gv = 2 * np.cos(2 * np.pi * (p1 + uu / N)) + 2 * np.cos(2 * np.pi * (p2 + vv / N)) - 1
    Y = N * np.abs(Gv)
    rr = np.hypot(uu, vv)
    assert np.all(Gv != 0)
    # the chord point: float64 value agrees with the 60-digit value
    jj = np.where((uu == ch["u"]) & (vv == ch["v"]))[0]
    assert len(jj) == 1
    assert abs(Y[jj[0]] / float(N * ch["val"]) - 1) < 1e-3
    # inside the window |w| < |w_j| / 2 the values stay above N^{-1/3}
    inner = rr < 0.5 * math.hypot(ch["u"], ch["v"])
    assert Y[inner].min() > N ** (-1 / 3)

    # asymptotic constants of the two Taylor terms along the convergent family
    cL = float(abs(g1) * mp.sqrt(1 + phi**2) / mp.sqrt(5))       # |L(w_i)| ~ cL / |w_i|
    tau_u, tau_v = -phi / mp.sqrt(1 + phi**2), 1 / mp.sqrt(1 + phi**2)
    cQ = float(abs(Q(tau_u, tau_v)))                               # |Q(w)| ~ cQ |w|^2
    rstar = (N * cL / cQ) ** (1 / 3)
    assert 0.8 < rstar / math.hypot(ch["u"], ch["v"]) < 1.25
    assert round(rstar, 1) == CAPTION["crossing"]
    assert round(float(ch["sstar"] / ch["s0"]), 4) == CAPTION["root_ratio"]
    # at -w_j the two terms have the same sign and add: far above the chord value
    jm = np.where((uu == -ch["u"]) & (vv == -ch["v"]))[0]
    assert len(jm) == 1 and Y[jm[0]] > 1e4 * Y[jj[0]] and Y[jm[0]] > 0.1

    fig, (ax1, ax2, ax3) = plt.subplots(1, 3, figsize=(10.5, 3.9), gridspec_kw={"width_ratios": [1.2, 1.0, 0.9]})
    ax1.loglog(rr, Y, ".", color=SLATE, ms=1.2, alpha=0.35, rasterized=True,
               label=r"all $w\in\mathbb{Z}^2$")
    rx = np.logspace(0, math.log10(R), 200)
    ax1.loglog(rx, cL / rx, "--", color=TEAL, lw=1.4, label=r"linear term $\asymp|w|^{-1}$")
    ax1.loglog(rx, cQ * rx**2 / N, "-.", color=AMBER, lw=1.4, label=r"curvature term $\asymp|w|^{2}/N$")
    # convergent points of both signs
    cx, cy = [], []
    for k in range(2, 12):
        for sg in (1, -1):
            u, v = -sg * F[k + 1], sg * F[k]
            if u * u + v * v <= R * R:
                cx.append(math.hypot(u, v))
                cy.append(N * abs(2 * math.cos(2 * math.pi * (p1 + u / N)) + 2 * math.cos(2 * math.pi * (p2 + v / N)) - 1))
    ax1.loglog(cx, cy, "o", mfc="none", mec=NAVY, ms=4.5, mew=1.0, label=r"convergents $\pm(-p_i,q_i)$")
    ax1.loglog([math.hypot(ch["u"], ch["v"])], [float(N * ch["val"])], "*", color=CRIMSON, mec="black",
               mew=0.6, ms=13, zorder=6, label=r"chord $w_j=(21,-13)$")
    ax1.axvline(N ** (1 / 3), color=SLATE, ls=":", lw=0.9)
    ax1.text(N ** (1 / 3) * 1.06, 1.5e-6, r"$|w|=N^{1/3}$", fontsize=8, color=SLATE)
    ax1.set_xlim(0.9, R * 1.1)
    ax1.set_ylim(1e-7, 1e2)
    # panel (a) shows only the values inside the axis range; the caption states how many lie above it
    assert len(Y) == CAPTION["window_points"] and int(np.sum(Y > 1e2)) == CAPTION["above_ylim"]
    assert Y.min() > 1e-7
    ax1.set_xlabel(r"Lattice step length $|w|$")
    ax1.set_ylabel(r"$N\,|G(P+w/N)|$")
    ax1.set_title(r"(a) Window at $P$, $N=47240$")
    ax1.grid(True, which="major", ls=":", lw=0.5, alpha=0.5)
    ax1.legend(loc="lower left", fontsize=7.6, frameon=True, framealpha=0.94, borderpad=0.3, labelspacing=0.25, handletextpad=0.4)

    # ---- (b) profile along the chord, normalized by |L| s0
    s0, Lw, Qw = ch["s0"], ch["L"], ch["Q"]
    scale = abs(Lw) * s0
    sgnL = 1 if Lw > 0 else -1
    xs = np.linspace(0, 2.1, 400)
    exact = [float(sgnL * ch["f"](mp.mpf(x) * s0) / scale) for x in xs]
    lin = sgnL * xs * float(Lw * s0 / scale)
    quad = sgnL * xs**2 * float(Qw * s0**2 / scale)
    ax2.axhline(0, color="black", lw=0.6)
    ax2.plot(xs, lin, "--", color=TEAL, lw=1.4, label=r"linear part $L(w_j)\,s$")
    ax2.plot(xs, quad, "-.", color=AMBER, lw=1.4, label=r"curvature part $Q(w_j)\,s^2$")
    ax2.plot(xs, exact, "-", color=NAVY, lw=2.0, label=r"$G(P+s\,w_j)$")
    xstar = float(ch["sstar"] / s0)
    ax2.plot([xstar], [0], "o", color=CRIMSON, ms=5, zorder=6)
    ax2.annotate(r"root $s^*$", xy=(xstar, 0), xytext=(1.35, 0.45), fontsize=8, color=CRIMSON,
                 arrowprops=dict(arrowstyle="->", color=CRIMSON, lw=0.8))
    ax2.axvspan(0.5, 2.0, color=SLATE, alpha=0.07, lw=0)
    ax2.text(0.53, -1.85, r"$[s_0/2,\,2s_0]$", ha="left", fontsize=8, color=SLATE)
    ax2.set_xlim(0, 2.1)
    ax2.set_ylim(-2.0, 2.0)
    ax2.set_xlabel(r"$s/s_0$, where $s_0=-L(w_j)/Q(w_j)$")
    ax2.set_ylabel(r"value$\,/\,(|L(w_j)|\,s_0)$")
    ax2.set_title(r"(b) Along the chord $P+s\,w_j$")
    ax2.grid(True, ls=":", lw=0.5, alpha=0.5)
    ax2.legend(loc="upper left", fontsize=7.6, frameon=True, framealpha=0.94)

    # ---- (c) rounding: the admissible levels N' (10 | N') next to the root, signed and rescaled
    offs = list(range(-60, 61, n0))
    Ns = [N + d for d in offs]
    ysN = [float(ch["f"](mp.mpf(1) / M) * mp.mpf(M) ** (mp.mpf(7) / 3)) for M in Ns]
    xroot = float(1 / ch["sstar"] - N)                      # real level where the chord meets the curve
    dense = np.linspace(offs[0], offs[-1], 241)
    yd = [float(ch["f"](1 / (N + mp.mpf(x))) * (N + mp.mpf(x)) ** (mp.mpf(7) / 3)) for x in dense]
    i_best = int(np.argmin(np.abs(np.array(offs) - xroot)))
    assert Ns[i_best] == N and int(np.argmin(np.abs(ysN))) == i_best
    assert abs(xroot) <= n0 / 2
    assert round(abs(ysN[i_best]), 2) == CAPTION["chord_scaled"]
    ax3.axhline(0, color="black", lw=0.6)
    ax3.axhspan(-CAPTION["chord_cap"], CAPTION["chord_cap"], color=SLATE, alpha=0.08, lw=0)
    ax3.plot(dense, yd, "-", color=NAVY, lw=1.0)
    ax3.plot(offs, ysN, "s", mfc="white", mec=SLATE, ms=4.5, mew=1.0, label=r"levels $N'$ with $10\mid N'$")
    ax3.plot([0], [ysN[i_best]], "s", color=CRIMSON, mec="black", mew=0.6, ms=6.5, zorder=6,
             label=r"nearest level $N=47240$")
    ax3.plot([xroot], [0], "o", color=CRIMSON, ms=4.5, zorder=6, label=r"root $1/s^*$")
    ax3.text(offs[0] + 2, -CAPTION["chord_cap"] - 12, r"band $\pm %.3f$" % CAPTION["chord_cap"], fontsize=7.8, color=SLATE, va="top")
    ax3.set_xlim(offs[0] - 4, offs[-1] + 4)
    ax3.set_ylim(-1.5 * max(abs(y) for y in ysN), 1.5 * max(abs(y) for y in ysN))
    ax3.set_xlabel(r"Level offset $N'-N$")
    ax3.set_ylabel(r"$N'^{\,7/3}\,G(P+w_j/N')$")
    ax3.set_title(r"(c) Rounding to a level")
    ax3.grid(True, ls=":", lw=0.5, alpha=0.5)
    ax3.legend(loc="upper left", fontsize=7.4, frameon=True, framealpha=0.94, borderpad=0.3, labelspacing=0.25, handletextpad=0.3)

    fig.tight_layout()
    fig.savefig(OUT_DIR / "p3_chord_window.pdf", metadata=PDF_META)
    preview(fig, "p3_chord_window.png")
    plt.close(fig)
    print("Wrote p3_chord_window.pdf  (N=%d, w=%s, N^(7/3)|G|=%.4f, s*/s0=%.6f, r*=%.2f, |w_j|=%.2f)"
          % (N, CAPTION["chord_w"], float(ch["scaled"]), xstar, rstar, math.hypot(ch["u"], ch["v"])))


if __name__ == "__main__":
    fig_820_cover()
    fig_chord_window()
    print("Both added Paper III figures built; the CAPTION numbers are asserted.")
