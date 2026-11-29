#!/usr/bin/env python3
"""Fetch the public VOA base and verify the complete compatibility patch."""
import hashlib
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parent.parent


def run(*args, cwd=None):
    return subprocess.check_output(args, cwd=cwd, text=True).strip()


def main():
    lock = json.loads((ROOT / "vendor/VOA.lock.json").read_text())
    patch = ROOT / lock["patch_file"]
    if hashlib.sha256(patch.read_bytes()).hexdigest() != lock["patch_sha256"]:
        raise SystemExit("Patch SHA256 mismatch")
    target = ROOT / lock["source_path"]
    base = lock["upstream_base_commit"]
    if not target.exists():
        target.mkdir()
        run("git", "init", str(target))
    if not (target / ".git").is_dir():
        raise SystemExit("Expected a dedicated Git checkout at vendor/VOA")
    head = subprocess.run(["git", "rev-parse", "--verify", "HEAD"], cwd=target,
                          capture_output=True, text=True)
    if head.returncode:
        if run("git", "status", "--porcelain", cwd=target):
            raise SystemExit("Refusing to populate a nonempty checkout")
        run("git", "fetch", "--depth=1", lock["upstream_url"], base, cwd=target)
        run("git", "checkout", "--detach", base, cwd=target)
    elif head.stdout.strip() != base:
        raise SystemExit("Existing checkout HEAD is not the pinned public base")
    if run("git", "rev-parse", "HEAD^{tree}", cwd=target) != lock["upstream_base_tree"]:
        raise SystemExit("Public base tree mismatch")
    tree = run("git", "write-tree", cwd=target)
    if tree == lock["upstream_base_tree"]:
        if run("git", "status", "--porcelain", cwd=target):
            raise SystemExit("Refusing to patch a dirty base checkout")
        run("git", "apply", "--check", "--index", str(patch), cwd=target)
        run("git", "apply", "--index", str(patch), cwd=target)
    if run("git", "write-tree", cwd=target) != lock["compatibility_tree"]:
        raise SystemExit("Patched source tree mismatch")
    run("git", "diff", "--exit-code", cwd=target)
    if run("git", "ls-files", "--others", "--exclude-standard", cwd=target):
        raise SystemExit("Unexpected untracked files in VOA checkout")
    print("Verified public base + patch: " + lock["compatibility_tree"])


if __name__ == "__main__":
    main()
