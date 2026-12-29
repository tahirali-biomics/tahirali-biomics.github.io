#!/usr/bin/env python3
"""Fetch every manifest-pinned input for one independent weekly notebook.

Run from the notebook working directory. Release assets require verified public
manifest URLs. Climate and TAIR files are reconstructed from official hosts.
"""

import argparse
import csv
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import urllib.request

BASE = "https://raw.githubusercontent.com/tahirali-biomics/tahirali-biomics.github.io/gh-pages/workshops/plant-genomics-in-practice/data/"
ADAPTER_URL = "https://raw.githubusercontent.com/usadellab/Trimmomatic/main/adapters/TruSeq3-PE.fa"
CLIMATE = {"climate/climate_data_summary.csv", "checkpoints/week16_inputs/week01_climate_rows.csv"}
TAIR = {"annotation/GFF_final_with_annotation_corrected.tsv", "population_vcf/At_defense_only.gff"}


def sha(path):
    h = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def fetch_support(data_root, name):
    path = data_root / name
    if not path.is_file():
        path.parent.mkdir(parents=True, exist_ok=True)
        urllib.request.urlretrieve(BASE + name, path)
    return path


def reconstruct(data_root, group):
    if group == "climate":
        script = fetch_support(data_root, "prepare_climate.py")
        fetch_support(data_root, "accession_coordinates_80.csv")
    else:
        script = fetch_support(data_root, "prepare_tair10_annotations.py")
        fetch_support(data_root, "defence_transcript_ids_614.txt")
    subprocess.run([sys.executable, str(script), "--data-root", str(data_root)], check=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--week", type=int, required=True, choices=range(1, 17))
    parser.add_argument("--manifest", required=True, help="Local manifest file or published HTTPS URL")
    parser.add_argument("--data-root", type=Path, default=Path("data"))
    args = parser.parse_args()
    if args.manifest.startswith("https://"):
        with urllib.request.urlopen(args.manifest, timeout=30) as response:
            text = response.read().decode("utf-8")
        rows = list(csv.DictReader(text.splitlines(), delimiter="\t"))
    else:
        with Path(args.manifest).open(newline="") as handle:
            rows = list(csv.DictReader(handle, delimiter="\t"))
    required = [row for row in rows if f"{args.week:02d}" in row["required_by_weeks"].split(",")]
    if not required:
        raise ValueError(f"Manifest lists no Week {args.week:02d} inputs")
    prepared = set()
    for row in required:
        name = row["filename"]
        target = Path(name) if name.startswith("checkpoints/") else args.data_root / name
        if not target.is_file():
            if name in CLIMATE:
                if "climate" not in prepared:
                    reconstruct(args.data_root, "climate")
                    prepared.add("climate")
                if name.startswith("checkpoints/"):
                    source = args.data_root / name
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(source, target)
            elif name in TAIR:
                if "tair" not in prepared:
                    reconstruct(args.data_root, "tair")
                    prepared.add("tair")
            elif name == "adapters/TruSeq3-PE.fa":
                with urllib.request.urlopen(ADAPTER_URL, timeout=30) as response:
                    raw = response.read()
                if hashlib.sha256(raw).hexdigest() != "6ee00d56987018e843fa4ed374eeaaa4852fdde0eaea4b544131c0aa15b5dfae":
                    raise ValueError("Official Trimmomatic adapter changed")
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(raw.removesuffix(b"\n"))
            else:
                if row.get("release_status") != "Verified" or row.get("url_verified") != "YES":
                    raise ValueError(f"Public release URL has not been verified for {name}")
                url = row.get("download_url", "")
                if not url.startswith("https://"):
                    raise ValueError(f"Missing HTTPS release URL for {name}")
                target.parent.mkdir(parents=True, exist_ok=True)
                urllib.request.urlretrieve(url, target)
        if target.stat().st_size != int(row["size_bytes"]) or sha(target) != row["sha256"]:
            raise ValueError(f"Input checksum mismatch for {name}; original file was not accepted")
        print(f"Week {args.week:02d} verified {name}")
    print(f"Week {args.week:02d}: {len(required)} manifest records ready")


if __name__ == "__main__":
    main()
