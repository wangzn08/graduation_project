"""Verify the archived sources and optionally export a runnable AT10 snapshot."""
import argparse
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
AT10 = HERE.parent / "at10"
CANDIDATES = ("pair384", "over384", "fold384", "quad512")


def check():
    hashes = {}
    for line in (HERE / "SHA256SUMS").read_text(encoding="utf8").splitlines():
        expected, name = line.split("  ", 1)
        if name in hashes or not (HERE / name).resolve().is_relative_to(HERE):
            raise ValueError(name)
        digest = hashlib.sha256((HERE / name).read_bytes()).hexdigest()
        if digest != expected:
            raise ValueError(f"SHA-256 mismatch: {name}")
        hashes[name] = digest

    aliases = json.loads((HERE / "vector_aliases.json").read_bytes())
    for name, source in aliases.items():
        if source not in hashes or name in hashes or not name.endswith(".txt"):
            raise ValueError(name)
    projects = {}
    for path in hashes:
        if not path.endswith("/rtl/sources.f"):
            continue
        prefix = path.removesuffix("/rtl/sources.f")
        directory = HERE / prefix
        files = (directory / "rtl/sources.f").read_text(encoding="utf8").splitlines()
        info = json.loads((directory / "docs/source.json").read_bytes())
        files.extend("tb/" + tb for tb in info["testbench_files"])
        files.extend(["constraints/hqc_kem_top.xdc", "scripts/simulate.py", "scripts/implement_ooc.tcl"])
        for item in files:
            if f"{prefix}/{item.strip()}" not in hashes:
                raise ValueError(f"Missing dependency in {prefix}: {item}")
        projects[prefix.removeprefix("at10/")] = prefix
    if len(projects) != 74:
        raise ValueError(f"Expected 74 snapshots, found {len(projects)}")
    for name in CANDIDATES:
        report = AT10 / "docs" / f"area20-{name}-routed.json"
        prefix = projects["area20_" + name]
        sources = json.loads(report.read_bytes())["sources"]
        for item, digest in sources.items():
            if hashes.get(f"{prefix}/{item}") != digest:
                raise ValueError(f"Route receipt mismatch: {prefix}/{item}")
        print(f"{name}: {len(sources)} routed inputs matched")
    print(f"Verified {len(hashes)} files, {len(projects)} manifests, {len(aliases)} vector aliases")
    return hashes, aliases, projects


def export(name, hashes, aliases, projects):
    prefix = projects[name] + "/"
    target = HERE / "build" / name
    target.mkdir(parents=True, exist_ok=False)
    for entry in (*hashes, *aliases):
        if not entry.startswith(prefix):
            continue
        dest = target / entry.removeprefix(prefix)
        if not dest.resolve().is_relative_to(target.resolve()):
            raise ValueError(entry)
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes((HERE / aliases.get(entry, entry)).read_bytes())
    # Original snapshots retain the Vivado path used on the measurement host.
    tcl = target / "scripts/implement_ooc.tcl"
    old = b"source {E:/graduation_project/hqc_prj/at10/experiments/vector_store/check_routed_clocks.tcl}"
    clocks = AT10 / "experiments/vector_store/check_routed_clocks.tcl"
    tcl.write_bytes(tcl.read_bytes().replace(old, f"source {{{clocks.as_posix()}}}".encode("utf8")))
    print(f"Exported {target}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--export", help="AT10 directory name, e.g. area20_pair384")
    args = parser.parse_args()
    data = check()
    if args.export:
        if args.export not in data[2]:
            parser.error("Unknown AT10 snapshot")
        export(args.export, *data)
