"""Verify the Information Topology Lean companion. Fails closed on any problem.

Checks, in order:
1. The borrowed `formal/` tree pins Lean v4.34.0 and Mathlib rev 7801e84..., and the
   `lean` binary from `lake env` reports version 4.34.0.
2. No `.lean` file contains a forbidden token (sorry, admit, native_decide, unsafe,
   axiom), not even in comments.
3. Every module compiles with the pinned `lean`. Outputs go only to
   $HOME/lean-build/information-topology (the old InfoTop outputs are deleted first).
4. `InfoTop/Audit.lean` prints the axioms of every public theorem, and each theorem
   depends only on propext, Classical.choice and Quot.sound.
5. The theorem sets in the sources, in Audit.lean, in the audit output and in
   LEAN_COVERAGE.md are all equal.

The script never writes inside `formal/` and never runs `lake build`, `lake update`,
`lake clean` or `lake exe cache get`. It only runs two read-only `lake env` queries there.
"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import json
import os
import re
import shutil
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "InfoTop"
FORMAL = Path("/Volumes/WD_BLACK/Projects/self-similar-calabi-yau-visualizer/formal")
OUT = Path.home() / "lean-build" / "information-topology"
TOOLCHAIN = "leanprover/lean4:v4.34.0"
MATHLIB_REV = "7801e8406155c31b340d28e2762f754d02b5e9b0"
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
MODULES = [
    "ResponseCore", "ResponseCollapse", "ResponseIteration", "ResponseFunctor",
    "GreenFilling", "WedgeRow", "ReverseDivisibility", "ChebyshevNewton",
    "HigherDegreeCore",
    # Paper III modules (added 2026-12-01; Papers I-II were checked with the nine above).
    "CurvedLocus", "GaugeNoGo", "CoverFourier", "HeisenbergSpectrum",
]
FORBIDDEN = re.compile(r"\b(sorry|sorryAx|admit|native_decide|unsafe|axiom)\b")
DECL = re.compile(
    r"(?m)^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(private|protected|noncomputable)[ \t]+)*"
    r"(theorem|lemma)[ \t]+([^\s:({\[]+)")


def fail(message):
    print(f"FAIL {message}")
    sys.exit(1)


def run(args, cwd=None, env=None):
    result = subprocess.run(args, cwd=cwd, env=env, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return result.returncode, result.stdout


def check_pins():
    toolchain = (FORMAL / "lean-toolchain").read_text().strip()
    if toolchain != TOOLCHAIN:
        fail(f"formal/lean-toolchain is {toolchain!r}, expected {TOOLCHAIN!r}")
    manifest = json.loads((FORMAL / "lake-manifest.json").read_text())
    mathlib = [p for p in manifest["packages"] if p.get("name") == "mathlib"]
    if len(mathlib) != 1 or mathlib[0].get("rev") != MATHLIB_REV:
        fail(f"Mathlib rev in formal/lake-manifest.json is not {MATHLIB_REV}")
    code, lean_path = run(["lake", "env", "printenv", "LEAN_PATH"], cwd=FORMAL)
    if code:
        fail(f"lake env printenv LEAN_PATH: {lean_path}")
    code, lean_bin = run(["lake", "env", "which", "lean"], cwd=FORMAL)
    if code:
        fail(f"lake env which lean: {lean_bin}")
    lean_bin = lean_bin.strip().splitlines()[-1]
    code, version = run([lean_bin, "--version"])
    if code or "version 4.34.0," not in version:
        fail(f"lean binary {lean_bin} reports {version.strip()!r}")
    return lean_path.strip().splitlines()[-1], lean_bin, version.strip()


def scan_sources():
    files = sorted(SRC.glob("*.lean"))
    expected = {f"{m}.lean" for m in MODULES} | {"Audit.lean"}
    if {f.name for f in files} != expected:
        fail(f"module files {sorted(f.name for f in files)} differ from {sorted(expected)}")
    names, per_module, imports = [], {}, {}
    for path in files:
        text = path.read_text()
        hit = FORBIDDEN.search(text)
        if hit:
            fail(f"forbidden token {hit.group(0)!r} in {path.name}")
        module = path.stem
        imports[module] = re.findall(r"(?m)^import InfoTop\.(\w+)", text)
        if module == "Audit":
            continue
        spaces = re.findall(r"(?m)^namespace\s+(\S+)", text)
        if spaces != ["InfoTop"]:
            fail(f"{path.name} must open exactly one namespace InfoTop, found {spaces}")
        decls = DECL.findall(text)
        for modifiers, kind, name in decls:
            if kind != "theorem" or modifiers or "." in name:
                fail(f"{path.name}: declaration {kind} {name} must be a plain public theorem")
        per_module[module] = [name for _, _, name in decls]
        names += per_module[module]
    if len(names) != len(set(names)):
        fail("duplicate theorem names")
    return set(names), per_module, imports


def compile_modules(lean_path, lean_bin, imports):
    target = OUT / "InfoTop"
    if target.exists():
        shutil.rmtree(target)
    target.mkdir(parents=True)
    logs = OUT / "verification"
    logs.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, LEAN_PATH=f"{lean_path}:{OUT}")
    done, failed = set(), []
    pending = list(MODULES)

    def build(module):
        args = [lean_bin, "-R", str(ROOT), "-o", str(target / f"{module}.olean"),
                "-i", str(target / f"{module}.ilean"), str(SRC / f"{module}.lean")]
        start = time.time()
        code, output = run(args, env=env)
        (logs / f"{module}.txt").write_text(output)
        return module, code, output, time.time() - start

    with ThreadPoolExecutor(max_workers=4) as pool:
        while pending:
            ready = [m for m in pending if set(imports[m]) <= done]
            if not ready:
                fail(f"import cycle or missing module among {pending}")
            for module, code, output, seconds in pool.map(build, ready):
                pending.remove(module)
                if code or "error" in output:
                    failed.append((module, output))
                else:
                    if output.strip():
                        print(f"  note: {module} printed output (see {logs / (module + '.txt')})")
                    print(f"  compiled {module} in {seconds:.0f} s")
                    done.add(module)
            if failed:
                for module, output in failed:
                    print(output)
                fail(f"compilation of {[m for m, _ in failed]}")
    return env


def run_audit(env, lean_bin, names):
    audit_text = (SRC / "Audit.lean").read_text()
    listed = re.findall(r"#print axioms InfoTop\.(\S+)", audit_text)
    if len(listed) != len(set(listed)) or set(listed) != names:
        fail(f"Audit.lean inventory: missing {sorted(names - set(listed))}, "
             f"extra {sorted(set(listed) - names)}")
    code, output = run([lean_bin, "-R", str(ROOT), str(SRC / "Audit.lean")], env=env)
    (OUT / "verification" / "axioms.txt").write_text(output)
    if code or "error" in output:
        print(output)
        fail("Audit.lean did not run cleanly")
    found = {}
    for name, axioms in re.findall(r"'InfoTop\.(\S+?)' depends on axioms: \[(.*?)\]", output, re.S):
        found[name] = {a.strip() for a in axioms.split(",") if a.strip()}
    for name in re.findall(r"'InfoTop\.(\S+?)' does not depend on any axioms", output):
        found[name] = set()
    if set(found) != names:
        fail(f"audit output: missing {sorted(names - set(found))}, extra {sorted(set(found) - names)}")
    bad = {n: a - ALLOWED for n, a in found.items() if a - ALLOWED}
    if bad:
        fail(f"unexpected axioms: {bad}")
    return found


def check_coverage(names):
    text = (ROOT / "LEAN_COVERAGE.md").read_text()
    cited = set(re.findall(r"`InfoTop\.([^`\s]+)`", text))
    if cited != names:
        fail(f"LEAN_COVERAGE.md: missing {sorted(names - cited)}, extra {sorted(cited - names)}")


def main():
    lean_path, lean_bin, version = check_pins()
    print(f"PASS pins: {TOOLCHAIN}, Mathlib {MATHLIB_REV[:7]}, {version}")
    names, per_module, imports = scan_sources()
    print(f"PASS forbidden-token scan of {len(MODULES) + 1} files")
    env = compile_modules(lean_path, lean_bin, imports)
    print(f"PASS compiled {len(MODULES)} modules into {OUT / 'InfoTop'}")
    found = run_audit(env, lean_bin, names)
    axiom_sets = sorted({", ".join(sorted(a)) or "(none)" for a in found.values()})
    print(f"PASS axiom audit: {len(found)} theorems; axiom sets used: {axiom_sets}")
    check_coverage(names)
    print("PASS LEAN_COVERAGE.md lists exactly the audited theorems")
    for module in MODULES:
        print(f"  {module}: {len(per_module[module])} theorems")
    print(f"PASS {len(names)} public theorems in {len(MODULES)} modules; zero holes; "
          f"axioms within {{propext, Classical.choice, Quot.sound}}")


if __name__ == "__main__":
    main()
