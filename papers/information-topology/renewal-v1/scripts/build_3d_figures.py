#!/usr/bin/env python3
"""Generate deterministic, publication-grade 3D figures for Information Topology
Renewal v1 (Paper I and Paper II) using sscyv-rust-engine v0.2.0.

Outputs 10 multi-panel PNG figures into `figures/engine3d/` and writes
`figures/engine3d/ENGINE3D_RECEIPT.json` with SHA-256 hashes, timings,
compositing-weight telemetry, and certified graph-filling witnesses.
"""

import json
import subprocess
import sys
from pathlib import Path

ENGINE_BIN = Path("/Volumes/WD_BLACK/Projects/sscyv-rust-engine/bin/sscyv-engine")
RENEWAL_DIR = Path(__file__).resolve().parent.parent
OUT_DIR = RENEWAL_DIR / "figures" / "engine3d"


def run_engine(args: list[str], payload: object) -> object:
    proc = subprocess.run(
        [str(ENGINE_BIN), *args],
        input=json.dumps(payload),
        text=True,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(
            f"sscyv-engine {' '.join(args)} failed (exit {proc.returncode}): {proc.stderr}"
        )
    return json.loads(proc.stdout)


def build_specs() -> list[dict]:
    out = lambda name: str(OUT_DIR / name)
    white = [1.0, 1.0, 1.0, 1.0]

    def base_shading(
        colormap: str = "viridis",
        channel: str = "scalar_field",
        wireframe: bool = True,
        unlit: bool = False,
        show_axes: bool = True,
        show_grid: bool = True,
        ssaa: int = 2,
        wireframe_opacity: float = 0.13,
    ) -> dict:
        return {
            "colormap": colormap,
            "channel": channel,
            "background_rgba": white,
            "wireframe": wireframe,
            "wireframe_opacity": wireframe_opacity,
            "wireframe_width": 0.65,
            "clearcoat": 0.55,
            "roughness": 0.28,
            "fresnel_strength": 0.24,
            "show_axes": show_axes,
            "show_grid": show_grid,
            "ssaa": ssaa,
            "unlit": unlit,
            "exact_transparency": True,
        }

    # Tight orthographic top-down cameras:
    # For [-0.5, 0.5]^2: dist=4.0, fov=19.5deg -> half_h = 4*tan(9.75deg) = 0.687
    ortho_unit_square = {
        "position": [0.0, 4.0, 0.0],
        "target": [0.0, 0.0, 0.0],
        "up": [0.0, 0.0, -1.0],
        "fov_deg": 19.5,
        "orthographic": True,
        "auto_fit": False,
    }
    # For [-pi, pi]^2: dist=12.0, fov=39.5deg -> half_h = 12*tan(19.75deg) = 4.31
    ortho_pi_square = {
        "position": [0.0, 12.0, 0.0],
        "target": [0.0, 0.0, 0.0],
        "up": [0.0, 0.0, -1.0],
        "fov_deg": 39.5,
        "orthographic": True,
        "auto_fit": False,
    }

    # ------------------------------------------------------------------
    # Paper I: Twisted Filling on Graphs (5 multi-panel 3D figures)
    # ------------------------------------------------------------------
    p1_gallery = {
        "surface": {
            "family": "hmr_twisted_graph",
            "preset": "bouquet_r2",
            "grid_u": 96,
            "grid_v": 96,
            "log_cap": 1.8,
        },
        "width": 1520,
        "height": 1160,
        "contours": [
            {
                "channel": "scalar_field",
                "levels": [0.4, 0.7, 1.0, 1.35],
                "color_rgba": [0.04, 0.06, 0.12, 0.90],
                "radius": 0.004,
            }
        ],
        "panels": [
            {
                "label": "(A) BOUQUET R2 (M=1.1662)",
                "surface": {
                    "family": "hmr_twisted_graph",
                    "preset": "bouquet_r2",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 1.8,
                },
                "camera": {"position": [1.8, 1.35, 1.9], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True),
            },
            {
                "label": "(B) THETA GRAPH (M=0.5167)",
                "surface": {
                    "family": "hmr_twisted_graph",
                    "preset": "theta",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 1.8,
                },
                "camera": {"position": [1.8, 1.35, 1.9], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True),
            },
            {
                "label": "(C) BARBELL GRAPH",
                "surface": {
                    "family": "hmr_twisted_graph",
                    "preset": "barbell",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 1.8,
                },
                "camera": {"position": [1.8, 1.35, 1.9], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True),
            },
            {
                "label": "(D) (1,2)-BOUQUET (ASYM)",
                "surface": {
                    "family": "hmr_twisted_graph",
                    "preset": "bouquet_12",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 1.8,
                },
                "camera": {"position": [1.8, 1.35, 1.9], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True),
            },
        ],
        "panel_cols": 2,
        "lock_panel_color_range": True,
        "lock_panel_camera_scale": True,
        "show_colorbar": True,
        "colorbar_label": "LN(1+FILL)",
        "show_panel_labels": True,
        "output": {"png_path": out("p1_3d_twisted_gallery.png")},
    }

    p1_theta_multiview = {
        "surface": {
            "family": "hmr_twisted_graph",
            "preset": "theta",
            "grid_u": 96,
            "grid_v": 96,
            "log_cap": 1.8,
        },
        "width": 1860,
        "height": 640,
        "contours": [
            {
                "channel": "scalar_field",
                "levels": [0.55, 0.85, 1.15, 1.50],
                "color_rgba": [0.05, 0.06, 0.10, 0.92],
                "radius": 0.004,
            }
        ],
        "panels": [
            {
                "label": "(A) THETA 3D RELIEF",
                "camera": {"position": [1.85, 1.25, 1.95], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("plasma", "scalar_field", True, False, True, True),
            },
            {
                "label": "(B) UNLIT TOP-DOWN MAP",
                "camera": ortho_unit_square,
                "shading": base_shading("plasma", "scalar_field", False, True, False, False),
            },
            {
                "label": "(C) LOW-ANGLE POLE PROFILE",
                "camera": {"position": [2.2, 0.55, 1.5], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("plasma", "scalar_field", True, False, True, True),
            },
        ],
        "panel_cols": 3,
        "lock_panel_color_range": True,
        "show_colorbar": True,
        "colorbar_label": "LN(1+FILL)",
        "show_panel_labels": True,
        "output": {"png_path": out("p1_3d_theta_multiview.png")},
    }

    # Use odd grid 81x81 to avoid the single 0-measure puncture y=(0,0) and display the exact
    # finite directional dipole limits cleanly without an artificial vertical needle.
    p1_dipole = {
        "surface": {
            "family": "hmr_marked_chain",
            "preset": "barbell_dipole",
            "grid_u": 81,
            "grid_v": 81,
            "log_cap": 2.0,
        },
        "width": 1520,
        "height": 700,
        "contours": [
            {
                "channel": "scalar_field",
                "levels": [0.52, 0.58, 0.64, 0.70, 0.78],
                "color_rgba": [0.04, 0.06, 0.12, 0.90],
                "radius": 0.004,
            }
        ],
        "panels": [
            {
                "label": "(A) BARBELL DIPOLE Z=E0-E1",
                "surface": {
                    "family": "hmr_marked_chain",
                    "preset": "barbell_dipole",
                    "grid_u": 81,
                    "grid_v": 81,
                    "log_cap": 2.0,
                },
                "camera": {"position": [1.7, 1.2, 1.8], "auto_fit": True, "fit_padding": 1.16},
                "shading": base_shading("cividis", "scalar_field", True, False, True, True),
            },
            {
                "label": "(B) THETA DIPOLE Z=E0-E1",
                "surface": {
                    "family": "hmr_marked_chain",
                    "preset": "theta_dipole",
                    "grid_u": 81,
                    "grid_v": 81,
                    "log_cap": 2.0,
                },
                "camera": {"position": [1.7, 1.2, 1.8], "auto_fit": True, "fit_padding": 1.16},
                "shading": base_shading("cividis", "scalar_field", True, False, True, True),
            },
        ],
        "panel_cols": 2,
        "lock_panel_color_range": True,
        "show_colorbar": True,
        "colorbar_label": "LN(1+FILL)",
        "show_panel_labels": True,
        "output": {"png_path": out("p1_3d_dipole_comparison.png")},
    }

    p1_wsym_nonsurj = {
        "surface": {
            "family": "hmr_twisted_graph",
            "preset": "bouquet_12",
            "grid_u": 96,
            "grid_v": 96,
            "log_cap": 1.8,
        },
        "width": 1520,
        "height": 700,
        "contours": [
            {
                "channel": "scalar_field",
                "levels": [0.35, 0.55, 0.85, 1.25],
                "color_rgba": [0.05, 0.07, 0.12, 0.92],
                "radius": 0.004,
            }
        ],
        "panels": [
            {
                "label": "(A) (1,2)-BOUQUET UNLIT MAP",
                "surface": {
                    "family": "hmr_twisted_graph",
                    "preset": "bouquet_12",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 1.8,
                },
                "camera": ortho_unit_square,
                "shading": base_shading("coolwarm", "scalar_field", False, True, False, False),
            },
            {
                "label": "(B) INDEX-2 NON-SURJ. POLES",
                "surface": {
                    "family": "hmr_twisted_graph",
                    "preset": "custom",
                    "num_vertices": 2,
                    "edges": [[0, 1, 0, 0], [0, 1, 2, 0], [0, 1, 0, 1]],
                    "base_vertex": 0,
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 1.8,
                },
                "camera": {"position": [1.85, 1.25, 1.95], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("plasma", "scalar_field", True, False, True, True),
            },
        ],
        "panel_cols": 2,
        "show_colorbar": True,
        "colorbar_label": "LN(1+FILL)",
        "show_panel_labels": True,
        "output": {"png_path": out("p1_3d_wsym_and_nonsurj.png")},
    }

    p1_cutaway_curv = {
        "surface": {
            "family": "hmr_twisted_graph",
            "preset": "bouquet_r2",
            "grid_u": 96,
            "grid_v": 96,
            "log_cap": 1.8,
        },
        "clip_planes": [{"normal": [0.7071, 0.0, 0.7071], "offset": 0.0}],
        "contours": [
            {
                "channel": "scalar_field",
                "levels": [0.45, 0.75, 1.1, 1.45],
                "color_rgba": [0.05, 0.07, 0.12, 0.92],
                "radius": 0.004,
            }
        ],
        "width": 1520,
        "height": 700,
        "panels": [
            {
                "label": "(A) R2 DIAGONAL POLE CUTAWAY",
                "surface": {
                    "family": "hmr_twisted_graph",
                    "preset": "bouquet_r2",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 1.8,
                },
                "camera": {"position": [-1.7, 1.15, -1.7], "auto_fit": True, "fit_padding": 1.16},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True),
            },
            {
                "label": "(B) THETA GAUSSIAN CURVATURE",
                "surface": {
                    "family": "hmr_twisted_graph",
                    "preset": "theta",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 1.8,
                },
                "camera": {"position": [-1.7, 1.15, -1.7], "auto_fit": True, "fit_padding": 1.16},
                "shading": base_shading("coolwarm", "gaussian_curvature", True, False, True, True),
            },
        ],
        "panel_cols": 2,
        "show_colorbar": True,
        "colorbar_label": "VALUE",
        "show_panel_labels": True,
        "output": {"png_path": out("p1_3d_cutaway_and_curvature.png")},
    }

    # ------------------------------------------------------------------
    # Paper II: Higher-Degree Twisted Filling Spectra (5 multi-panel 3D figures)
    # ------------------------------------------------------------------
    p2_curved_multiview = {
        "surface": {
            "family": "hmr_curved_locus",
            "power_m": 1,
            "grid_u": 144,
            "grid_v": 144,
            "log_cap": 4.2,
            "embed_torus": False,
        },
        "contours": [
            {
                "channel": "scalar_field",
                "levels": [0.5, 1.2, 2.0, 3.0],
                "color_rgba": [0.05, 0.06, 0.12, 0.90],
                "radius": 0.022,
            }
        ],
        "width": 1860,
        "height": 640,
        "panels": [
            {
                "label": "(A) X1 OBLIQUE 3D RELIEF",
                "camera": {"position": [6.5, 4.8, 6.8], "auto_fit": True, "fit_padding": 1.15},
                "shading": base_shading("plasma", "scalar_field", True, False, True, True, 2, 0.08),
            },
            {
                "label": "(B) UNLIT TOP-DOWN OVAL MAP",
                "camera": ortho_pi_square,
                "shading": base_shading("plasma", "scalar_field", False, True, False, False),
            },
            {
                "label": "(C) LOW-ANGLE WALL PROFILE",
                "camera": {"position": [7.5, 2.1, 5.0], "auto_fit": True, "fit_padding": 1.15},
                "shading": base_shading("plasma", "scalar_field", True, False, True, True, 2, 0.08),
            },
        ],
        "panel_cols": 3,
        "lock_panel_color_range": True,
        "show_colorbar": True,
        "colorbar_label": "LN(1+|F|^-1)",
        "show_panel_labels": True,
        "output": {"png_path": out("p2_3d_curved_locus_multiview.png")},
    }

    p2_xm_progression = {
        "surface": {
            "family": "hmr_curved_locus",
            "power_m": 1,
            "grid_u": 144,
            "grid_v": 144,
            "log_cap": 5.2,
            "embed_torus": False,
        },
        "width": 1860,
        "height": 640,
        "panels": [
            {
                "label": "(A) X1: |F|^-1",
                "surface": {
                    "family": "hmr_curved_locus",
                    "power_m": 1,
                    "grid_u": 144,
                    "grid_v": 144,
                    "log_cap": 5.2,
                    "embed_torus": False,
                },
                "camera": {"position": [6.8, 4.8, 7.0], "auto_fit": True, "fit_padding": 1.15},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True, 2, 0.08),
            },
            {
                "label": "(B) X2: |F|^-2",
                "surface": {
                    "family": "hmr_curved_locus",
                    "power_m": 2,
                    "grid_u": 144,
                    "grid_v": 144,
                    "log_cap": 5.2,
                    "embed_torus": False,
                },
                "camera": {"position": [6.8, 4.8, 7.0], "auto_fit": True, "fit_padding": 1.15},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True, 2, 0.08),
            },
            {
                "label": "(C) X3: |F|^-3",
                "surface": {
                    "family": "hmr_curved_locus",
                    "power_m": 3,
                    "grid_u": 144,
                    "grid_v": 144,
                    "log_cap": 5.2,
                    "embed_torus": False,
                },
                "camera": {"position": [6.8, 4.8, 7.0], "auto_fit": True, "fit_padding": 1.15},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True, 2, 0.08),
            },
        ],
        "panel_cols": 3,
        "lock_panel_color_range": True,
        "lock_panel_camera_scale": True,
        "show_colorbar": True,
        "colorbar_label": "LN(1+|F|^-M)",
        "show_panel_labels": True,
        "output": {"png_path": out("p2_3d_xm_progression.png")},
    }

    p2_torus_embed = {
        "surface": {
            "family": "hmr_curved_locus",
            "power_m": 1,
            "grid_u": 160,
            "grid_v": 160,
            "log_cap": 4.8,
            "embed_torus": True,
        },
        "width": 1520,
        "height": 700,
        "panels": [
            {
                "label": "(A) X1 EMBEDDED ON T2",
                "surface": {
                    "family": "hmr_curved_locus",
                    "power_m": 1,
                    "grid_u": 160,
                    "grid_v": 160,
                    "log_cap": 4.8,
                    "embed_torus": True,
                },
                "camera": {"position": [4.6, 3.5, 4.8], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True, 2, 0.07),
            },
            {
                "label": "(B) X2 EMBEDDED ON T2",
                "surface": {
                    "family": "hmr_curved_locus",
                    "power_m": 2,
                    "grid_u": 160,
                    "grid_v": 160,
                    "log_cap": 4.8,
                    "embed_torus": True,
                },
                "camera": {"position": [4.6, 3.5, 4.8], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("plasma", "scalar_field", True, False, True, True, 2, 0.07),
            },
        ],
        "panel_cols": 2,
        "lock_panel_camera_scale": True,
        "show_colorbar": True,
        "colorbar_label": "LN(1+FILL)",
        "show_panel_labels": True,
        "output": {"png_path": out("p2_3d_curved_torus_embed.png")},
    }

    p2_heisenberg_dual = {
        "surface": {
            "family": "hmr_heisenberg_spectrum",
            "grid_u": 96,
            "grid_v": 96,
            "log_cap": 2.2,
            "include_torus_reference": True,
        },
        "width": 1860,
        "height": 640,
        "panels": [
            {
                "label": "(A) HEISENBERG VS T2 SHEETS",
                "camera": {"position": [1.8, 1.15, 2.0], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("cividis", "branch_index", True, False, True, True, 2, 0.09),
            },
            {
                "label": "(B) HEISENBERG UNLIT MAP",
                "surface": {
                    "family": "hmr_marked_chain",
                    "preset": "heisenberg_chain",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 2.2,
                },
                "camera": ortho_unit_square,
                "shading": base_shading("plasma", "scalar_field", False, True, False, False),
            },
            {
                "label": "(C) LOW-ANGLE SPIKE RATIO",
                "camera": {"position": [2.2, 0.45, 1.6], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("cividis", "branch_index", True, False, True, True, 2, 0.09),
            },
        ],
        "panel_cols": 3,
        "show_colorbar": True,
        "colorbar_label": "LN(1+F1)",
        "show_panel_labels": True,
        "output": {"png_path": out("p2_3d_heisenberg_vs_torus.png")},
    }

    p2_heisenberg_cutaway = {
        "surface": {
            "family": "hmr_heisenberg_spectrum",
            "grid_u": 96,
            "grid_v": 96,
            "log_cap": 2.2,
            "include_torus_reference": True,
        },
        "clip_planes": [{"normal": [0.0, 0.0, 1.0], "offset": 0.0}],
        "contours": [
            {
                "channel": "scalar_field",
                "levels": [0.45, 0.85, 1.35, 1.85],
                "color_rgba": [0.05, 0.07, 0.12, 0.90],
                "radius": 0.004,
            }
        ],
        "width": 1520,
        "height": 700,
        "panels": [
            {
                "label": "(A) HEISENBERG/T2 CUTAWAY",
                "surface": {
                    "family": "hmr_heisenberg_spectrum",
                    "grid_u": 96,
                    "grid_v": 96,
                    "log_cap": 2.2,
                    "include_torus_reference": True,
                },
                "camera": {"position": [1.35, 0.95, -2.05], "auto_fit": True, "fit_padding": 1.14},
                "shading": base_shading("viridis", "scalar_field", True, False, True, True, 2, 0.09),
            },
            {
                "label": "(B) X2 CURVED LOCUS CUTAWAY",
                "surface": {
                    "family": "hmr_curved_locus",
                    "power_m": 2,
                    "grid_u": 144,
                    "grid_v": 144,
                    "log_cap": 4.8,
                    "embed_torus": False,
                },
                "camera": {"position": [5.5, 4.0, -6.4], "auto_fit": True, "fit_padding": 1.15},
                "shading": base_shading("plasma", "scalar_field", True, False, True, True, 2, 0.08),
            },
        ],
        "panel_cols": 2,
        "show_colorbar": True,
        "colorbar_label": "LN(1+FILL)",
        "show_panel_labels": True,
        "output": {"png_path": out("p2_3d_cutaway_poles.png")},
    }

    return [
        p1_gallery,
        p1_theta_multiview,
        p1_dipole,
        p1_wsym_nonsurj,
        p1_cutaway_curv,
        p2_curved_multiview,
        p2_xm_progression,
        p2_torus_embed,
        p2_heisenberg_dual,
        p2_heisenberg_cutaway,
    ]


def run_certifications() -> dict:
    certs = {}
    for preset, y in [
        ("bouquet_r2", [1e-8, 0.0]),
        ("theta", [0.21, 0.05]),
        ("barbell", [0.21, 0.05]),
        ("bouquet_12", [0.5, 0.0]),
        ("bouquet_12", [0.0, 0.5]),
    ]:
        key = f"{preset}@{y[0]},{y[1]}"
        res = run_engine(
            ["eval", "--spec", "-"],
            {"query": "certify_graph_filling", "preset": preset, "y": y},
        )["result"]
        ver = run_engine(
            ["eval", "--spec", "-"],
            {"query": "verify_certificate", "certificate": res},
        )["result"]
        assert ver["valid"] is True, f"Certificate verification failed for {key}"
        certs[key] = {
            "status": res["status"],
            "verified": ver["valid"],
            "lattice_index_exact": res["lattice_index_exact"],
            "tree_chord_gap_lower_bound": res["tree_chord_gap_lower_bound"],
            "fill_lower": res["fill_lower"],
            "fill_upper": res["fill_upper"],
        }
    return certs


def main() -> int:
    if not ENGINE_BIN.exists():
        print(f"ERROR: engine binary not found at {ENGINE_BIN}", file=sys.stderr)
        return 1
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    specs = build_specs()
    receipts = run_engine(["batch", "--spec", "-"], specs)

    summary_rows = []
    for i, r in enumerate(receipts, 1):
        assert r["status"] == "ok", f"spec {i} failed: {r['status']}"
        tel = r["telemetry"]
        sum_w = sum(b["compositing_weight"] for b in tel["branch_contributions"]) + tel[
            "background_weight_fraction"
        ]
        assert abs(sum_w - 1.0) < 1e-3, f"spec {i} weight conservation failed: {sum_w}"
        f0 = r["files"][0]
        summary_rows.append(
            {
                "index": i,
                "path": Path(f0["path"]).name,
                "surface_kind": r["surface_kind"],
                "width": r["width"],
                "height": r["height"],
                "bytes": f0["bytes"],
                "sha256": f0["sha256"],
                "build_ms": round(r["build_ms"], 2),
                "render_ms": round(r["render_ms"], 2),
                "coverage": round(tel["coverage_fraction"], 4),
                "sum_weight": round(sum_w, 6),
                "clipped_user": tel["triangles_user_clipped"],
                "clipped_frustum": tel["triangles_frustum_clipped"],
            }
        )
        print(
            f"[{i:2d}] {Path(f0['path']).name:32s} {r['width']}x{r['height']} "
            f"bytes={f0['bytes']:7d} build={r['build_ms']:6.1f}ms render={r['render_ms']:6.1f}ms "
            f"sum_w={sum_w:.5f} sha256={f0['sha256'][:12]}"
        )

    certs = run_certifications()
    receipt_doc = {
        "engine_bin": str(ENGINE_BIN),
        "engine_version": "0.2.0",
        "figures": summary_rows,
        "graph_filling_certificates": certs,
    }
    receipt_path = OUT_DIR / "ENGINE3D_RECEIPT.json"
    receipt_path.write_text(json.dumps(receipt_doc, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {receipt_path} ({len(summary_rows)} figures, {len(certs)} verified certificates)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
