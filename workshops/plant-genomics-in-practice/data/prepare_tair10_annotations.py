#!/usr/bin/env python3
"""Rebuild the two course annotations from official historical TAIR10 files.

This program downloads directly from TAIR for academic use. It does not
redistribute the 42 MB GFF3 or 25 MB description release. Keep TAIR's terms
and citation with derived teaching work: https://www.arabidopsis.org/ .
"""

import argparse
import csv
import hashlib
import io
from pathlib import Path
import urllib.request

PARENTS = {
    "TAIR10_GFF3_genes.gff": (
        "https://www.arabidopsis.org/api/download-files/download?filePath=Genes%2FTAIR10_genome_release%2FTAIR10_gff3%2FTAIR10_GFF3_genes.gff",
        "2fbeeb5e7a77296f3be51ec7f1cb7d790906a4e401d936fc85596da7b8c358be",
    ),
    "TAIR10_functional_descriptions": (
        "https://www.arabidopsis.org/api/download-files/download?filePath=Genes%2FTAIR10_genome_release%2FTAIR10_functional_descriptions",
        "b28862b8a309a9e9f253c0358fc7d6a298b1d3856296cf6957eb982aa0397024",
    ),
}
FULL_SHA256 = "351abba544ed8786d79852cecbf9230b62bf7533fd592bc8d594f140ce43b801"
DEFENCE_SHA256 = "7b06e73aafe9e27747a83fc659049339e3147e953543ca8c5e50aa3239a6a560"
DESC_FIELDS = ("Type", "Short_description", "Curator_summary", "Computational_description")
HEADER = ("Model_name", *(f"V{i}" for i in range(1, 10)), "dup_colmn", *DESC_FIELDS)


def sha(path):
    h = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def require_parent(folder, name):
    url, expected = PARENTS[name]
    path = folder / name
    if not path.exists():
        folder.mkdir(parents=True, exist_ok=True)
        urllib.request.urlretrieve(url, path)
    if sha(path) != expected:
        raise ValueError(f"TAIR changed {name}; do not substitute a different annotation release")
    return path


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--cache", type=Path, default=Path("/tmp/pgip_tair10_official"))
    parser.add_argument("--data-root", type=Path, default=Path("data"))
    parser.add_argument("--defence-ids", type=Path, default=Path(__file__).with_name("defence_transcript_ids_614.txt"))
    args = parser.parse_args()
    gff = require_parent(args.cache, "TAIR10_GFF3_genes.gff")
    desc = require_parent(args.cache, "TAIR10_functional_descriptions")
    with desc.open(newline="") as handle:
        header = next(handle).rstrip("\n").split("\t")
        descriptions = {}
        for line in handle:
            fields = line.rstrip("\n").split("\t")
            if len(fields) != len(header):
                raise ValueError("Unexpected official TAIR10 description field count")
            row = dict(zip(header, fields))
            descriptions[row["Model_name"]] = row
    ids = args.defence_ids.read_text().splitlines()
    if len(ids) != 614 or len(set(ids)) != 614:
        raise ValueError("Defence transcript selection must contain 614 distinct IDs")
    selected = set(ids)
    full = io.StringIO(newline="")
    full.write("\t".join(HEADER) + "\n")
    subset = io.StringIO(newline="")
    found = []
    count = 0
    with gff.open() as handle:
        for line in handle:
            parts = line.rstrip("\n").split("\t")
            if len(parts) != 9 or parts[2] != "mRNA":
                continue
            model = next((f[3:] for f in parts[8].split(";") if f.startswith("ID=")), None)
            if not model or model not in descriptions:
                raise ValueError(f"Missing official TAIR10 description for {model}")
            fields = [model, *parts, model, *(descriptions[model][key] for key in DESC_FIELDS)]
            full.write("\t".join(fields) + "\n")
            count += 1
            if model in selected:
                subset.write("\t".join(fields) + "\r\n")
                found.append(model)
    if count != 35386 or found != ids:
        raise ValueError("TAIR10 model count or author-selected subset order changed")
    outputs = (
        (args.data_root / "annotation/GFF_final_with_annotation_corrected.tsv", full.getvalue().encode(), FULL_SHA256),
        (args.data_root / "population_vcf/At_defense_only.gff", subset.getvalue().encode(), DEFENCE_SHA256),
    )
    for path, content, expected in outputs:
        if hashlib.sha256(content).hexdigest() != expected:
            raise ValueError(f"Exact TAIR10 reconstruction failed for {path}; original teaching file remains unchanged")
        if path.exists() and sha(path) != expected:
            raise ValueError(f"Existing {path} differs from the verified original; not overwritten")
        path.parent.mkdir(parents=True, exist_ok=True)
        if not path.exists():
            path.write_bytes(content)
        print(f"Verified {path}: {expected}")


if __name__ == "__main__":
    main()
