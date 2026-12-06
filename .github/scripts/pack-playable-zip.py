"""Split a rolling playable ZIP into ordinary ZIPs below the asset cap."""
import argparse
import shutil
import tempfile
import zipfile
from copy import copy
from pathlib import Path

GITHUB_LIMIT = 2 * 1024**3
PART_TARGET = 1536 * 1024**2


def prepare(source_path, output_dir, cap=GITHUB_LIMIT):
    if not 0 < cap <= GITHUB_LIMIT:
        raise ValueError("ZIP cap must be positive and at most 2 GiB")
    if output_dir.exists() and any(output_dir.iterdir()):
        raise ValueError("asset output directory must be empty")
    output_dir.mkdir(parents=True, exist_ok=True)
    if source_path.stat().st_size < cap:
        dest = output_dir / source_path.name
        shutil.copyfile(source_path, dest)
        return [dest]

    with tempfile.TemporaryDirectory(dir=output_dir) as work, zipfile.ZipFile(source_path) as source:
        work = Path(work)
        parts = []
        names = set()
        groups = []
        group, total = [], 22
        for entry in source.infolist():
            if entry.filename in names:
                raise ValueError(f"Duplicate ZIP path: {entry.filename}")
            names.add(entry.filename)
            cost = entry.compress_size + 256 + 2 * len(entry.filename.encode("utf-8"))
            if group and total + cost >= min(cap, PART_TARGET):
                groups.append(group)
                group, total = [], 22
            group.append(entry)
            total += cost
        if group:
            groups.append(group)

        def write_group(entries):
            part = work / f"{source_path.stem}-part{len(parts) + 1:02d}.zip"
            with zipfile.ZipFile(part, "w", compresslevel=6) as output:
                for entry in entries:
                    # Stream to cap memory and preserve path, mode and directory entries.
                    info = copy(entry)
                    if entry.is_dir():
                        output.writestr(info, b"")
                    else:
                        with source.open(entry) as original, output.open(info, "w") as clone:
                            shutil.copyfileobj(original, clone, length=2**20)
            if part.stat().st_size >= cap:
                part.unlink()
                if len(entries) == 1:
                    raise ValueError(
                        f"{entries[0].filename} cannot fit into a single ZIP asset "
                        f"under {cap} bytes; reduce or repackage that game file before publishing"
                    )
                halfway = len(entries) // 2
                write_group(entries[:halfway])
                write_group(entries[halfway:])
                return
            parts.append(part)

        for group in groups:
            write_group(group)
        if not parts:
            raise ValueError("No playable ZIP parts produced")
        result = [output_dir / part.name for part in parts]
        for part, dest in zip(parts, result):
            part.replace(dest)
        return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--cap", type=int, default=GITHUB_LIMIT, help="strict maximum ZIP size in bytes")
    args = parser.parse_args()
    try:
        for asset in prepare(args.source, args.output, args.cap):
            print(f"{asset.name}: {asset.stat().st_size} bytes")
    except (OSError, ValueError, zipfile.BadZipFile) as error:
        parser.exit(1, f"{error}\n")
