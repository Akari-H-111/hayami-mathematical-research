#!/usr/bin/env python3
"""Generate deterministic, publication-grade figures for Information Topology Paper III.

Outputs into papers/information-topology/paper3/figures/:
  1. p3_congruence_growth.pdf  — (a) g(N) up to N=2000 vs N^(-4/3), 4pi^2 N^(-2), N^(-7/3);
                                 (b) 5_2 knot Fill_1(Y_N) oscillating between N and >= N^2.
  2. p3_chord_geometry.pdf     — (a) Oval G=0 with all 20 torsion zeros (orders 3, 10, 12) & tangents;
                                 (b) Golden chord cancellation at (1/10, 3/10) + N^(7/3)|G| up to 10^24.
  3. p3_3d_anisotropic_bulge.png — 3-panel 3D relief + contour map + local (u,v) transition cross-section
                                   of log(1 + M_{X,3}(y)) for the (G^2, GH) complex.
  4. p3_phase_transition.pdf   — (a) Exact double phase-transition Hausdorff dimension curves (l=2, l=3 vs X_1);
                                 (b) Transition-shell threshold D_alpha(theta) monotonicity across alpha.
"""
import math
from pathlib import Path
import numpy as np
import mpmath as mp
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import cm
from matplotlib.colors import Normalize
from mpl_toolkits.mplot3d import Axes3D  # noqa: F401

mp.mp.dps = 80

OUT_DIR = Path(__file__).resolve().parent.parent / "figures"
OUT_DIR.mkdir(parents=True, exist_ok=True)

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


def compute_g_values(Nmax: int = 2000):
    Ns = []
    gs = []
    for N in range(2, Nmax + 1):
        a = np.arange(0, N // 2 + 1)
        ca = 2.0 * np.cos(2.0 * np.pi * a / N)
        ca_asc = ca[::-1]
        targets = 1.0 - ca_asc
        mask = (targets >= -2.1) & (targets <= 2.1)
        t_sub = targets[mask]
        idx = np.searchsorted(ca_asc, t_sub)
        m = len(ca_asc)
        d0 = np.abs(ca_asc[np.clip(idx - 1, 0, m - 1)] - t_sub)
        d1 = np.abs(ca_asc[np.clip(idx, 0, m - 1)] - t_sub)
        d2 = np.abs(ca_asc[np.clip(idx + 1, 0, m - 1)] - t_sub)
        dists = np.minimum(np.minimum(d0, d1), d2)
        nz = dists[dists > 1e-12]
        if len(nz) == 0:
            continue
        gN = float(nz.min())
        tiny_pos = np.where(dists <= 1e-12)[0]
        if len(tiny_pos) > 0:
            a_asc_idx = np.arange(N // 2, -1, -1)[mask]
            for pos in tiny_pos:
                ai = int(a_asc_idx[pos])
                for off in (-1, 0, 1):
                    jj = int(np.clip(idx[pos] + off, 0, m - 1))
                    bi = N // 2 - jj
                    val = abs(2 * mp.cos(2 * mp.pi * ai / N) + 2 * mp.cos(2 * mp.pi * bi / N) - 1)
                    if val > mp.mpf("1e-40") and float(val) < gN:
                        gN = float(val)
        Ns.append(N)
        gs.append(gN)
    return np.array(Ns, dtype=float), np.array(gs, dtype=float)


def fig1_congruence_growth():
    Ns, gs = compute_g_values(2000)
    mod3 = (Ns.astype(int) % 3 == 0)

    # 5_2 knot Fill_1(Y_N) = max_{a in Z/N} 1/(sqrt(2) |2t^2 - 3t + 2|)
    # Note |2 e^{2it} - 3 e^{it} + 2| = |4 cos(2pi a/N) - 3|!
    N52 = np.arange(2, 2001)
    fill52 = np.empty(len(N52), dtype=float)
    theta52 = math.acos(0.75) / (2.0 * math.pi)
    env52 = np.empty(len(N52), dtype=float)
    for i, N in enumerate(N52):
        a = np.arange(0, N // 2 + 1)
        vals = np.abs(4.0 * np.cos(2.0 * np.pi * a / N) - 3.0)
        fill52[i] = 1.0 / (math.sqrt(2.0) * float(vals.min()))
        frac = abs(N * theta52 - round(N * theta52))
        env52[i] = N / frac

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.1))

    # Panel (a)
    ax1.loglog(Ns[~mod3], gs[~mod3], ".", color=SLATE, ms=2.1, alpha=0.55, label=r"$N \ \mathrm{mod}\ 3 \neq 0$")
    ax1.loglog(Ns[mod3], gs[mod3], ".", color=NAVY, ms=2.5, alpha=0.80, label=r"$N \ \mathrm{mod}\ 3 = 0$")

    # Reference slopes
    nx = np.logspace(np.log10(10), np.log10(2000), 200)
    ax1.loglog(nx, 9.55 * nx ** (-4.0 / 3.0), "--", color=AMBER, lw=1.4, label=r"$C N^{-4/3}$ (all large $N$)")
    ax1.loglog(nx, 4.0 * math.pi**2 * nx ** (-2.0), "-", color=TEAL, lw=1.4, label=r"$4\pi^2 N^{-2}$ ($3 \mid N$ upper)")
    ax1.loglog(nx, 35.0 * nx ** (-7.0 / 3.0), "-.", color=CRIMSON, lw=1.4, label=r"$C' N^{-7/3}$ (chord slope)")

    # Highlight record N = 1249 and N = 61
    idx1249 = int(np.where(Ns == 1249)[0][0])
    ax1.scatter([1249], [gs[idx1249]], color=CRIMSON, s=36, zorder=6)
    ax1.annotate(
        r"$N=1249$ ($\mathrm{exp}=2.844$)",
        xy=(1249, gs[idx1249]),
        xytext=(150, gs[idx1249] * 1.4),
        arrowprops=dict(arrowstyle="->", color=CRIMSON, lw=0.9),
        fontsize=8.0, color=CRIMSON,
    )
    ax1.set_xlabel(r"Congruence level $N$")
    ax1.set_ylabel(r"$g(N) = \mathrm{Fill}_3(X_{1,N})^{-1}$")
    ax1.set_title(r"(a) Curved oval $G=0$: $g(N)$ for $N \leq 2000$")
    ax1.set_xlim(5, 2300)
    ax1.set_ylim(5e-10, 5.0)
    ax1.grid(True, which="major", ls=":", lw=0.5, alpha=0.6)
    ax1.legend(loc="lower left", frameon=True, framealpha=0.92)

    # Panel (b)
    ax2.loglog(N52, fill52, ".", color=NAVY, ms=2.0, alpha=0.65, label=r"$\mathrm{Fill}_1(Y_N)$ for $5_2$")
    # Running records (convergents of theta_52)
    rec_x, rec_y = [], []
    best = 0.0
    for n_val, f_val in zip(N52, fill52):
        if f_val > best:
            best = f_val
            rec_x.append(n_val)
            rec_y.append(f_val)
    ax2.loglog(rec_x, rec_y, "o-", color=CRIMSON, ms=3.2, lw=1.0, label=r"Record levels (convergents)")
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
    fig.savefig(OUT_DIR / "p3_congruence_growth.pdf")
    plt.close(fig)
    print("Wrote p3_congruence_growth.pdf")


def fig2_chord_geometry():
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.2))

    # Panel (a): Oval G = 0 on [-0.5, 0.5]^2 with all 20 torsion zeros
    xs = np.linspace(-0.5, 0.5, 600)
    ys = np.linspace(-0.5, 0.5, 600)
    X, Y = np.meshgrid(xs, ys)
    Z = 2.0 * np.cos(2.0 * np.pi * X) + 2.0 * np.cos(2.0 * np.pi * Y) - 1.0
    ax1.contour(X, Y, Z, levels=[0.0], colors=[NAVY], linewidths=2.0)

    # All 20 torsion zeros
    ord3 = [(1/3, 0), (-1/3, 0), (0, 1/3), (0, -1/3)]
    ord10 = [(s1*0.1, s2*0.3) for s1 in (-1, 1) for s2 in (-1, 1)] + \
            [(s1*0.3, s2*0.1) for s1 in (-1, 1) for s2 in (-1, 1)]
    ord12 = [(s1/4, s2/6) for s1 in (-1, 1) for s2 in (-1, 1)] + \
            [(s1/6, s2/4) for s1 in (-1, 1) for s2 in (-1, 1)]

    ax1.scatter([p[0] for p in ord3], [p[1] for p in ord3], c=TEAL, s=52, marker="s", zorder=5, label=r"Order $3$ ($4$ pts, rational tangent)")
    ax1.scatter([p[0] for p in ord10], [p[1] for p in ord10], c=CRIMSON, s=55, marker="o", zorder=6, label=r"Order $10$ ($8$ pts, slope $\pm 1/\varphi, \pm\varphi$)")
    ax1.scatter([p[0] for p in ord12], [p[1] for p in ord12], c=AMBER, s=46, marker="^", zorder=5, label=r"Order $12$ ($8$ pts, slope $\pm 2/\sqrt{3}, \pm\sqrt{3}/2$)")

    # Draw tangent at (1/3, 0) and at (1/10, 3/10)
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

    # Panel (b): Golden & Order-12 chord verification N^(7/3) |G| vs log10 N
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
        logN_gold.append(float(mp.log10(N)))
        scaled_gold.append(float(val * (mp.mpf(N) ** (mp.mpf(7) / 3))))

    # Order-12 point (1/4, 1/6), grad G = (-4pi, -2sqrt(3)pi), ratio beta = sqrt(3)/2
    # Continued fraction convergents of sqrt(3)/2:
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
        # choose sign so L(w) * Q(w) < 0
        # At (1/4, 1/6): G_1 = -4pi, G_2 = -2sqrt(3)pi, G_11 = 0, G_22 = -4pi^2
        # L(u,v) = -4pi u - 2sqrt(3)pi v = -4pi (u + (sqrt(3)/2) v)
        # Q(u,v) = -2 pi^2 v^2 < 0
        # Need L > 0, so u + beta*v < 0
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

    ax2.plot(logN_gold, scaled_gold, "o-", color=CRIMSON, ms=4.5, lw=1.1, label=r"$(1/10, 3/10)$ Fibonacci chords")
    ax2.plot(logN_12, scaled_12, "^--", color=AMBER, ms=4.5, lw=1.0, label=r"$(1/4, 1/6)$ $\sqrt{3}/2$ chords")
    ax2.axhline(46.02, color=NAVY, ls=":", lw=1.2, label=r"Asymptotic rounding cap $\approx 46.0$")
    ax2.set_xlabel(r"$\log_{10} N_j$")
    ax2.set_ylabel(r"$N_j^{7/3} |G(P + w_j / N_j)|$")
    ax2.set_title("(b) Curvature\u2013tangent cancellation ($N_j \\leq 10^{25}$)")
    ax2.set_ylim(0, 62)
    ax2.grid(True, ls=":", lw=0.5, alpha=0.6)
    ax2.legend(loc="upper left", fontsize=7.5, frameon=True, framealpha=0.94, ncol=1)

    fig.tight_layout()
    fig.savefig(OUT_DIR / "p3_chord_geometry.pdf")
    plt.close(fig)
    print("Wrote p3_chord_geometry.pdf")


def fig3_anisotropic_bulge():
    # Compute log(1 + M_{X,3}(y)) for (G^2, GH) on [-0.5, 0.5]^2
    n = 241
    xs = np.linspace(-0.5, 0.5, n)
    ys = np.linspace(-0.5, 0.5, n)
    X, Y = np.meshgrid(xs, ys)
    G = 2.0 * np.cos(2.0 * np.pi * X) + 2.0 * np.cos(2.0 * np.pi * Y) - 1.0
    H = 2.0 * np.cos(2.0 * np.pi * X) + 1.0
    denom = np.abs(G) * np.sqrt(G**2 + H**2)
    M = np.where(denom > 1e-12, 1.0 / np.maximum(denom, 1e-12), 1e12)
    cap = 6.2
    L = np.minimum(np.log1p(M), cap)

    fig = plt.figure(figsize=(12.6, 4.15), dpi=240)
    # Explicit clean axes positions (zero overlap!)
    ax1 = fig.add_axes([0.005, 0.14, 0.285, 0.78], projection="3d")
    ax2 = fig.add_axes([0.415, 0.22, 0.22, 0.66])
    cax = fig.add_axes([0.415, 0.08, 0.22, 0.035])
    ax3 = fig.add_axes([0.725, 0.16, 0.26, 0.74])

    # Panel (a): 3D relief
    ax1.plot_surface(
        X, Y, L, cmap=cm.plasma, rstride=2, cstride=2,
        linewidth=0.0, antialiased=True, vmin=0.0, vmax=cap, shade=True
    )
    ax1.view_init(elev=34, azim=-50)
    ax1.set_xlabel(r"$y_1$", labelpad=4)
    ax1.set_ylabel(r"$y_2$", labelpad=4)
    ax1.set_zlabel(r"$\ln(1+M)$", labelpad=3)
    ax1.set_title(r"(a) $(G^2, GH)$ 3D filling surface", pad=2)
    ax1.set_zlim(0, cap + 0.2)
    ax1.tick_params(labelsize=7.8)

    # Panel (b): Top-down contour map
    im = ax2.imshow(L, origin="lower", extent=[-0.5, 0.5, -0.5, 0.5], cmap=cm.plasma, vmin=0.0, vmax=cap, aspect="equal")
    ax2.contour(X, Y, G, levels=[0.0], colors=["white"], linewidths=0.95, linestyles="--")
    ax2.scatter([1/3, -1/3], [0, 0], c="#00E5FF", edgecolor="black", s=44, zorder=6, label=r"Bulges $(\pm 1/3, 0)$")
    ax2.set_xlabel(r"$y_1$")
    ax2.set_ylabel(r"$y_2$")
    ax2.set_title(r"(b) Oval collar and twin bulges", pad=6)
    ax2.legend(loc="lower center", fontsize=7.5, frameon=True, framealpha=0.92)

    cbar = fig.colorbar(im, cax=cax, orientation="horizontal")
    cbar.set_label(r"$\ln(1 + M_{X,3}(y))$ (capped at $6.2$)", fontsize=8.3)
    cbar.ax.tick_params(labelsize=7.8)

    # Panel (c): Zoom near (1/3, 0) showing curved sublevel sets {M >= lambda} for 3 values of lambda
    u = np.linspace(-0.075, 0.045, 420)
    v = np.linspace(-0.18, 0.18, 420)
    U, V = np.meshgrid(u, v)
    Y1 = 1.0 / 3.0 + U
    Gz = 2.0 * np.cos(2.0 * np.pi * Y1) + 2.0 * np.cos(2.0 * np.pi * V) - 1.0
    Hz = 2.0 * np.cos(2.0 * np.pi * Y1) + 1.0
    sig = np.abs(Gz) * np.sqrt(Gz**2 + Hz**2)
    ax3.contourf(U, V, sig, levels=[0, 0.002, 0.015, 0.08], colors=[CRIMSON, AMBER, "#F4D06F"], alpha=0.84)
    ax3.contour(U, V, sig, levels=[0.002, 0.015, 0.08], colors=["#5B1413", "#6B3D08", NAVY], linewidths=0.9)
    ax3.contour(U, V, Gz, levels=[0.0], colors=["white"], linewidths=1.3)
    ax3.scatter([0], [0], c="#00E5FF", edgecolor="black", s=38, zorder=6)
    ax3.set_xlabel(r"$u = y_1 - 1/3$")
    ax3.set_ylabel(r"$v = y_2$")
    ax3.set_title(r"(c) Transition zoom ($\sigma \leq 0.08, 0.015, 0.002$)", pad=6)
    ax3.grid(True, ls=":", lw=0.45, alpha=0.5)

    fig.savefig(OUT_DIR / "p3_3d_anisotropic_bulge.png", dpi=240)
    plt.close(fig)
    print("Wrote p3_3d_anisotropic_bulge.png")


def fig4_phase_transition():
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.0))

    # Panel (a): Dimension vs alpha
    a = np.linspace(0.05, 8.0, 600)
    collar = np.minimum(2.0, 1.0 + 2.0 / (1.0 + a))
    bulge2 = np.minimum(2.0, (3.0 + a / 4.0) / (1.0 + a / 2.0))
    dim_l2 = np.maximum(collar, bulge2)
    bulge3 = np.minimum(2.0, (3.0 + a / 3.0) / (1.0 + a / 2.0))
    dim_l3 = np.maximum(collar, bulge3)

    ax1.plot(a, collar, "--", color=SLATE, lw=1.4, label=r"Isotropic oval $X_1$: $1 + \frac{2}{1+\alpha}$")
    ax1.plot(a, dim_l2, "-", color=NAVY, lw=2.2, label=r"$(G^2, GH)$ ($\ell=2$): transitions at $\frac{4}{3}, 3$")
    ax1.plot(a, dim_l3, "-.", color=TEAL, lw=1.6, label=r"Finite-contact $\ell=3$: transitions at $\frac{3}{2}, 5$")

    # Mark transition points for l=2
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

    # Panel (b): Transition shell threshold D_alpha(theta)
    for alpha_val, col, ls, lbl in [
        (2.0, CRIMSON, "-", r"$\alpha = 2 < 3$ (bulge $\theta=\alpha/4$ wins)"),
        (3.0, TEAL, "--", r"$\alpha = 3$ (flat crossover $D_3 \equiv 3/2$)"),
        (5.0, NAVY, "-.", r"$\alpha = 5 > 3$ (collar $\theta=0$ wins)"),
    ]:
        th = np.linspace(0.0, alpha_val / 4.0, 200)
        Dth = (3.0 + alpha_val - 3.0 * th) / (1.0 + alpha_val - 2.0 * th)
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
    fig.savefig(OUT_DIR / "p3_phase_transition.pdf")
    plt.close(fig)
    print("Wrote p3_phase_transition.pdf")


if __name__ == "__main__":
    fig1_congruence_growth()
    fig2_chord_geometry()
    fig3_anisotropic_bulge()
    fig4_phase_transition()
    print("ALL PAPER III FIGURES GENERATED SUCCESSFULLY.")
