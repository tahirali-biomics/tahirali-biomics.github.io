"""Correct only source-evidenced page dates after Quarto writes the sitemap.

Quarto uses rendered output mtimes, including for unchanged pages copied from
an older local build. Update this mapping only when the corresponding source
page changes, with its source modification evidence recorded in the PR.
"""

from __future__ import annotations

import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SITEMAP = ROOT / "_site/sitemap.xml"
SITE_URL = "https://tahirali-biomics.github.io/"
# index.qmd: git show 9d0ce7c --format=%aI (2026-09-03T18:19:16+02:00).
# projects.qmd: current focused source correction made on 2026-12-11.
SOURCE_LASTMOD = {"index.html": "2026-09-03", "projects.html": "2026-12-11"}


def main() -> None:
    original = SITEMAP.read_text(encoding="utf-8")
    updated = original
    for page, date in SOURCE_LASTMOD.items():
        url = re.escape(SITE_URL + page)
        pattern = re.compile(
            rf"(<url>\s*<loc>{url}</loc>\s*<lastmod>)[^<]+(</lastmod>)"
        )
        updated, count = pattern.subn(lambda match: match[1] + date + match[2], updated)
        if count != 1:
            raise RuntimeError(f"Expected exactly one sitemap entry for {page}: {count}")
    if updated != original:
        SITEMAP.write_text(updated, encoding="utf-8")
    print("Corrected source-evidenced sitemap dates for index.html and projects.html")


if __name__ == "__main__":
    main()
