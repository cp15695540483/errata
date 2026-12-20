"""Compare a downloaded mooncakes package against a git commit tree.

Usage:
  moon add cp15695540483/errata@<version> in a throwaway project, then
  python tools/compare_package.py --commit <sha> --package <dir>

The package is what mooncakes served; the tree is the committed blob of
`<sha>` (read through `ls-tree`/`cat-file`, so the host's autocrlf setting
cannot rewrite it).

Every common file is compared byte for byte. A file whose bytes differ only by
CRLF vs LF is reported as EOL and does not count as a content mismatch; the
Windows publishes of 0.5.3 and 0.5.4 rewrote `moon.mod` with CRLF, everything
else was LF.
"""

import argparse
import hashlib
import subprocess
import sys
from pathlib import Path

# Packaging drops VCS files and adds a generated trace.json.
EXCLUDED_TREE_PREFIXES = (".github/",)
EXCLUDED_TREE_NAMES = {".gitignore"}
PACKAGING_EXTRAS = {"trace.json"}


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def commit_tree(repo: str, commit: str) -> dict[str, bytes]:
    listing = subprocess.run(
        ["git", "-C", repo, "ls-tree", "-r", "--full-tree", commit],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    out: dict[str, bytes] = {}
    for line in listing.splitlines():
        if not line:
            continue
        meta, path = line.split("\t", 1)
        _mode, kind, obj = meta.split()
        if kind != "blob":
            continue
        out[path] = subprocess.run(
            ["git", "-C", repo, "cat-file", "-p", obj],
            check=True,
            capture_output=True,
        ).stdout
    return out


def package_tree(root: Path) -> dict[str, bytes]:
    out: dict[str, bytes] = {}
    for path in sorted(root.rglob("*")):
        if path.is_file():
            out[path.relative_to(root).as_posix()] = path.read_bytes()
    return out


def normalized(data: bytes) -> bytes:
    return data.replace(b"\r\n", b"\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=".")
    ap.add_argument("--commit", required=True)
    ap.add_argument("--package", required=True)
    args = ap.parse_args()

    tree = commit_tree(args.repo, args.commit)
    pkg = package_tree(Path(args.package))

    common = sorted(set(tree) & set(pkg))
    identical = [p for p in common if tree[p] == pkg[p]]
    eol_only = [
        p
        for p in common
        if tree[p] != pkg[p] and normalized(tree[p]) == normalized(pkg[p])
    ]
    differ = [p for p in common if p not in identical and p not in eol_only]
    only_pkg = sorted(set(pkg) - set(tree))
    only_tree = sorted(set(tree) - set(pkg))

    print(f"commit        {args.commit}")
    print(f"tree files    {len(tree)}")
    print(f"pkg files     {len(pkg)}")
    print(
        f"common        {len(common)} identical={len(identical)} "
        f"eol_only={len(eol_only)} differ={len(differ)}"
    )
    for p in differ:
        print(
            f"DIFF          {p}  tree={sha256(tree[p])[:12]} pkg={sha256(pkg[p])[:12]}"
        )
    for p in eol_only:
        print(f"EOL_ONLY      {p}")
    for p in only_pkg:
        print(f"ONLY_PKG      {p}")
    for p in only_tree:
        print(f"ONLY_TREE     {p}")

    unexpected = list(differ)
    unexpected += [p for p in only_pkg if p not in PACKAGING_EXTRAS]
    unexpected += [
        p
        for p in only_tree
        if p not in EXCLUDED_TREE_NAMES
        and not any(p.startswith(prefix) for prefix in EXCLUDED_TREE_PREFIXES)
    ]
    print(f"RESULT        {'MATCH' if not unexpected else 'MISMATCH'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
