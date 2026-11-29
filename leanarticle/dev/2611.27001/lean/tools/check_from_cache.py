#!/usr/bin/env python3
"""Compile public project and needed VOA sources without using a VOA/root cache.

Run on Linux with the pinned Lean runtime. Cache roots must be the accepted
Mathlib/CFSG package libraries (including their pinned transitive packages).
Python prepares a measured queue, then replaces itself with Bash before Lean.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shlex
import subprocess
import sys


def sha(path):
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def uncomment(text):
    # Lean block comments nest. Preserve line breaks for header matching.
    out, i, depth = [], 0, 0
    while i < len(text):
        if text.startswith("/-", i):
            depth += 1
            i += 2
        elif depth and text.startswith("-/", i):
            depth -= 1
            i += 2
        elif not depth and text.startswith("--", i):
            end = text.find("\n", i)
            i = len(text) if end < 0 else end
        else:
            out.append(text[i] if not depth or text[i] == "\n" else " ")
            i += 1
    if depth:
        raise SystemExit("Unterminated block comment")
    return "".join(out)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--lean", type=Path, required=True)
    ap.add_argument("--cache-root", type=Path, action="append", required=True)
    ap.add_argument("--output", type=Path, required=True)
    args = ap.parse_args()
    root = Path(__file__).resolve().parent.parent
    lean = args.lean.resolve(strict=True)
    caches = [p.resolve(strict=True) for p in args.cache_root]
    output = args.output.resolve()
    if output.exists():
        raise SystemExit("Output must be absent; no previous root/VOA artifacts allowed")
    lock = json.loads((root / "vendor/VOA.lock.json").read_text())
    voa = root / lock["source_path"]
    base = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=voa, text=True).strip()
    if base != lock["upstream_base_commit"]:
        raise SystemExit("VOA must start from the pinned public v1.0.5 base")
    tree = subprocess.check_output(["git", "write-tree"], cwd=voa, text=True).strip()
    if tree != lock["compatibility_tree"]:
        raise SystemExit("VOA source tree differs from published patch lock")
    subprocess.run(["git", "diff", "--exit-code"], cwd=voa, check=True)
    root_files = subprocess.check_output(["git", "ls-files", "*.lean"], cwd=root,
                                         text=True).splitlines()
    sources = {p[:-5].replace("/", "."): root / p for p in root_files}
    voa_files = subprocess.check_output(["git", "ls-files", "VOA/*.lean"], cwd=voa,
                                        text=True).splitlines()
    for relative in voa_files:
        name = relative[:-5].replace("/", ".")
        sources[name] = voa / relative
    cached = {}
    inventory = []
    for cache in caches:
        if not cache.is_dir():
            raise SystemExit("Cache root is not a directory: " + str(cache))
        for p in cache.rglob("*"):
            if not p.is_file():
                continue
            relative = p.relative_to(cache)
            module = str(relative.with_suffix("")).replace("/", ".")
            if relative.parts[0] in {"VOA", "MoonshineMinimal"} or p.name in {
                "VOA.olean", "MoonshineMinimal.olean"
            } or module in sources:
                raise SystemExit("Forbidden VOA/project cache artifact: " + str(p))
            inventory.append({"path": str(p), "sha256": sha(p)})
            if p.suffix == ".olean":
                name = str(relative)[:-6].replace("/", ".")
                if name in cached:
                    raise SystemExit("Ambiguous duplicate cached module: " + name)
                cached[name] = p
        # Native libraries can be needed in addition to selected olean imports.
        for p in cache.parent.iterdir():
            if p.is_file():
                inventory.append({"path": str(p), "sha256": sha(p)})
    runtime = lean.parent.parent / "lib/lean"
    visiting, done, queue = set(), set(), []

    def visit(name):
        if name in done:
            return
        if name in visiting:
            raise SystemExit("Import cycle at " + name)
        if name not in sources:
            if name in cached or (runtime / (name.replace(".", "/") + ".olean")).is_file():
                done.add(name)
                return
            raise SystemExit("Missing source or allowed cached module: " + name)
        visiting.add(name)
        text = uncomment(sources[name].read_text())
        for line in text.splitlines():
            if re.fullmatch(r"\s*(?:(?:public|private)\s+)?import\s*", line):
                raise SystemExit("Unsupported multiline import in " + name)
            m = re.match(r"^\s*(?:(?:public|private)\s+)?import\s+(.+)$", line)
            if m:
                for dependency in m.group(1).split():
                    if not re.fullmatch(r"[\w.]+", dependency):
                        raise SystemExit("Unsupported import syntax in " + name)
                    visit(dependency)
        visiting.remove(name)
        done.add(name)
        queue.append(name)

    for p in root_files:
        visit(p[:-5].replace("/", "."))
    output.mkdir(parents=True)
    lib = output / "lib/lean"
    lib.mkdir(parents=True)
    receipt = {
        "root_head": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root,
                                               text=True).strip(),
        "root_status": subprocess.check_output(["git", "status", "--porcelain"], cwd=root,
                                                 text=True),
        "voa_tree": tree,
        "voa_public_base": base,
        "toolchain": (root / "lean-toolchain").read_text().strip(),
        "lean_sha256": sha(lean),
        "cache_inputs": inventory,
        "queue": [{"module": n, "source": str(sources[n]), "sha256": sha(sources[n]),
                   "source_root": str(voa if n.startswith("VOA.") else root),
                   "lean_options": (["-DrelaxedAutoImplicit=false", "-DmaxSynthPendingDepth=3",
                                     "-Dpp.unicode.fun=true"] if n.startswith("VOA.")
                                    else ["-DautoImplicit=false"])}
                  for n in queue],
        "voa_cache_reused": False,
        "root_cache_reused": False,
        "total_seconds_limit": 1800,
        "module_seconds_limit": 300,
    }
    (output / "inputs.json").write_text(json.dumps(receipt, indent=2) + "\n")
    q = shlex.quote
    commands = ["#!/usr/bin/env bash", "set -euo pipefail", "cd " + q(str(root)),
                "finish() { local rc=$?; date -u +%FT%TZ > " + q(str(output / "finished.txt")) +
                "; echo \"$rc\" > " + q(str(output / "exit-code.txt")) + "; }",
                "trap finish EXIT",
                "date -u +%FT%TZ > " + q(str(output / "started.txt")),
                q(str(lean)) + " --version > " + q(str(output / "lean-version.txt")),
                "grep -F '4.35.0-rc3' " + q(str(output / "lean-version.txt"))]
    for name in queue:
        options = (" -DrelaxedAutoImplicit=false -DmaxSynthPendingDepth=3 -Dpp.unicode.fun=true"
                   if name.startswith("VOA.") else " -DautoImplicit=false")
        target = lib / (name.replace(".", "/") + ".olean")
        log = output / (name + ".log")
        resources = output / (name + ".resources")
        commands.extend([
            "cd " + q(str(voa if name.startswith("VOA.") else root)),
            "mkdir -p " + q(str(target.parent)),
            "echo " + q("MODULE_START " + name),
            "/usr/bin/time -v -o " + q(str(resources)) +
            " /usr/bin/timeout --kill-after=2s 300s " + q(str(lean)) +
            options + " -o " + q(str(target)) + " " + q(str(sources[name])) +
            " > " + q(str(log)) + " 2>&1 || { rc=$?; cat " + q(str(log)) +
            "; exit \"$rc\"; }",
            "cat " + q(str(log)),
            "if grep -F 'sorryAx' " + q(str(log)) + "; then exit 1; fi",
            "sha256sum " + q(str(target)) + " >> " + q(str(output / "outputs.sha256")),
            "echo " + q("MODULE_PASS " + name),
        ])
    commands.extend([
        q(sys.executable) + " " + q(str(Path(__file__).resolve())) +
        " --audit-logs " + q(str(output)),
        "echo PUBLIC_SOURCE_COMPILATION_AND_AUDIT_PASS",
    ])
    runner = output / "run.sh"
    runner.write_text("\n".join(commands) + "\n")
    env = dict(os.environ)
    for name in ("LEAN_PATH", "LEAN_SRC_PATH", "LEAN_SYSROOT", "LD_LIBRARY_PATH",
                 "DYLD_LIBRARY_PATH"):
        env.pop(name, None)
    env["LEAN_PATH"] = ":".join(map(str, [lib, *caches]))
    os.execve("/usr/bin/timeout", ["timeout", "--kill-after=2s", "1800s",
                                  "/bin/bash", str(runner)], env)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "--audit-logs":
        output = Path(sys.argv[2])
        targets = {}
        for log in output.glob("*.log"):
            text = log.read_text()
            for name, axioms in re.findall(r"'([^']+)' depends on axioms:\s*\[([^]]*)\]", text):
                values = [a.strip() for a in axioms.split(",") if a.strip()]
                if set(values) - {"propext", "Classical.choice", "Quot.sound"}:
                    raise SystemExit("Unexpected axiom dependency for " + name)
                targets[name] = values
            for name in re.findall(r"'([^']+)' does not depend on any axioms", text):
                targets[name] = []
        if not {"MoonshineMinimal.northStar", "MoonshineMinimal.monsterAutEquiv",
                "MoonshineMinimal.moonshineConjecture"} <= targets.keys():
            raise SystemExit("Missing final named theorem/isomorphism audit outputs")
        (output / "axiom-audit.json").write_text(json.dumps(targets, indent=2) + "\n")
        print("AXIOM_AUDIT_PASS", len(targets))
    else:
        main()
