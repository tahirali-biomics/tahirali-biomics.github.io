#!/usr/bin/env python3
"""Recreate the course's WorldClim 2.1 tables from the official raster.

WorldClim rasters are fetched from the official host and are never mirrored by
this programme. Coordinates are the 80 public 1001 Genomes accessions selected
for teaching. This script uses the containing cell, as in raster::extract.
"""

import argparse
import csv
import hashlib
import io
from pathlib import Path
import urllib.request
import zipfile

import numpy as np
from PIL import Image

URL = "https://geodata.ucdavis.edu/climate/worldclim/2_1/base/wc2.1_10m_bio.zip"
ARCHIVE_SHA256 = "00513224583665ec0f2f955a4ec252730c4deb2004cce9e793492a3f26df4dcf"
COURSE_SHA256 = "fc62b8ad8036f15fa9c38647bc0f1ab8f7c2695ee5fd83b167f2aeb20264f03e"
CHECKPOINT_SHA256 = "34c009cb638d54e7bd77c5528a71967bf74197cafd5aca4e426acf5f1423742c"
FIELDS = ("pop", "sample", "lon", "lat", "Annual_Temp_C", "Max_Temp_Warmest_C", "Min_Temp_Coldest_C", "Annual_Precip_mm")
BIO = {"Annual_Temp_C": 1, "Max_Temp_Warmest_C": 5, "Min_Temp_Coldest_C": 6, "Annual_Precip_mm": 12}


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--coordinates", type=Path, default=Path(__file__).with_name("accession_coordinates_80.csv"))
    parser.add_argument("--archive", type=Path, default=Path("/tmp/pgip_wc2.1_10m_bio.zip"))
    parser.add_argument("--data-root", type=Path, default=Path("data"))
    args = parser.parse_args()
    if not args.archive.is_file():
        args.archive.parent.mkdir(parents=True, exist_ok=True)
        urllib.request.urlretrieve(URL, args.archive)
    if sha256(args.archive.read_bytes()) != ARCHIVE_SHA256:
        raise ValueError("Official WorldClim archive checksum differs from the verified release; stop and review upstream changes.")
    with args.coordinates.open(newline="") as handle:
        coordinates = list(csv.DictReader(handle))
    if len(coordinates) != 80 or len({r["sample"] for r in coordinates}) != 80:
        raise ValueError("Expected exactly 80 distinct accession coordinates")
    rows = [dict(record) for record in coordinates]
    with zipfile.ZipFile(args.archive) as zf:
        for column, number in BIO.items():
            name = f"wc2.1_10m_bio_{number}.tif"
            image = np.asarray(Image.open(io.BytesIO(zf.read(name))))
            if image.shape != (1080, 2160):
                raise ValueError(f"Unexpected 10-minute raster grid for {name}: {image.shape}")
            for record in rows:
                lon, lat = float(record["lon"]), float(record["lat"])
                x = int((lon + 180) * 6)
                y = int((90 - lat) * 6)
                record[column] = format(float(image[y, x]), ".15g")
    course = io.StringIO(newline="")
    course.write(",".join(f'"{name}"' for name in FIELDS) + "\n")
    for row in rows:
        course.write(",".join([f'"{row["pop"]}"', *(row[name] for name in FIELDS[1:])]) + "\n")
    checkpoint = io.StringIO(newline="")
    writer = csv.DictWriter(checkpoint, fieldnames=FIELDS, lineterminator="\n")
    writer.writeheader()
    checkpoint_rows = [dict(row) for row in rows]
    # The previously validated Week-16 CSV was exported through pandas; its
    # decimal writer used one fewer displayed digit in this single small value.
    # This changes serialization only (the parsed float differs by 3e-17).
    for row in checkpoint_rows:
        if row["sample"] == "9524":
            row["Min_Temp_Coldest_C"] = format(float(row["Min_Temp_Coldest_C"]), ".14g")
    writer.writerows(checkpoint_rows)
    outputs = (
        (args.data_root / "climate/climate_data_summary.csv", course.getvalue().encode(), COURSE_SHA256),
        (args.data_root / "checkpoints/week16_inputs/week01_climate_rows.csv", checkpoint.getvalue().encode(), CHECKPOINT_SHA256),
    )
    for path, data, expected in outputs:
        if sha256(data) != expected:
            raise ValueError(f"Official extraction does not reproduce {path}; original files remain untouched")
        if path.exists() and sha256(path.read_bytes()) != expected:
            raise ValueError(f"Existing {path} differs from verified teaching file; it was not overwritten")
        path.parent.mkdir(parents=True, exist_ok=True)
        if not path.exists():
            path.write_bytes(data)
        print(f"Verified {path}: {expected}")


if __name__ == "__main__":
    main()
