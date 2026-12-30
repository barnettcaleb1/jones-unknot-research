"""Recompile the Jones library in isolation and compare its axiom reports."""
from pathlib import Path
import argparse
import os
import re
import subprocess
import tempfile

root = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--record", action="store_true", help="regenerate audit.txt after review")
args = parser.parse_args()
pin = (root / "lean-toolchain").read_text().strip().split(":v")[-1]
version = subprocess.check_output(["lean", "--version"], cwd=root, text=True)
if "version " + pin + "," not in version:
    raise SystemExit("Expected Lean " + pin)
modules = {str(p.relative_to(root).with_suffix("")).replace(os.sep, "."): p
           for p in [root / "Jones.lean", *(root / "Jones").rglob("*.lean")]}
done = set()
log = [f"Lean {pin}    warnings as errors    fresh local oleans"]
allowed = {"propext", "Classical.choice", "Quot.sound"}
banned = re.compile(r"\b(?:sorry|admit|axiom|unsafe|native_decide)\b|\bset_option\s+debug\.")

def build(name, parents):
    if name in done:
        return
    if name not in modules or name in parents:
        raise SystemExit("Missing or cyclic module " + name)
    src = modules[name]
    text = src.read_text()
    if banned.search(text):
        raise SystemExit("Please review " + name + " for disallowed constructs")
    for dep in re.findall(r"^import\s+(Jones(?:\.[\w]+)*)\s*$", text, re.M):
        build(dep, parents | {name})
    path = src.relative_to(root)
    out = Path(tmp) / path.with_suffix(".olean")
    out.parent.mkdir(exist_ok=True, parents=True)
    print(name, flush=True)
    result = subprocess.run(["lean", "-DwarningAsError=true", "-o", str(out), str(path)],
                            cwd=root, env=env, text=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT)
    if result.returncode:
        raise SystemExit(result.stdout)
    reports = result.stdout.strip().splitlines()
    if len(reports) != len(re.findall(r"^#print axioms ", text, re.M)):
        raise SystemExit("Unexpected output\n" + result.stdout)
    log.append("\n" + name)
    for line in reports:
        match = re.fullmatch(r"'.+' depends on axioms: \[(.*)\]", line)
        if match:
            if set(match.group(1).split(", ")) - allowed:
                raise SystemExit(line)
        elif "does not depend on any axioms" not in line:
            raise SystemExit(line)
        log.append(line)
    done.add(name)

with tempfile.TemporaryDirectory(prefix="jones-library-") as tmp:
    env = dict(os.environ)
    env["LEAN_PATH"] = os.pathsep.join(filter(None, [tmp, env.get("LEAN_PATH")]))
    build("Jones", set())
if set(modules) != done:
    raise SystemExit("Unimported sources " + repr(set(modules) - done))
report = root / "audit.txt"
content = "\n".join(log) + "\n"
if args.record:
    report.write_text(content)
elif content != report.read_text():
    raise SystemExit("Axiom report changed. Review before recording.")
print("Audit OK.")
