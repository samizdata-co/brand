#!/usr/bin/env python3
"""Save the favicon of every role and degree in cv.json into cv/icons/.

Uses the same Google favicon service as nicu.md. Icons are kept in the repo so
the build works offline and doesn't change under you; run this again after
adding a role or degree with a new domain. Domains with no favicon
get no file, and the CV falls back to icons/_fallback.svg; to use your own,
save it as icons/<domain>.png or .svg and run this script again.
"""

import json
import sys
import urllib.error
import urllib.request
from pathlib import Path
from urllib.parse import urlparse

HERE = Path(__file__).resolve().parent
ICONS = HERE / "icons"
SERVICE = (
    "https://t1.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON"
    "&fallback_opts=TYPE,SIZE,URL&url=https://{domain}&size=64"
)


def domains() -> list[str]:
    data = json.loads((HERE.parent / "data" / "cv.json").read_text(encoding="utf-8"))
    urls = [item.get("url") for section in ("work", "education") for item in data[section]]
    return sorted({urlparse(u).hostname for u in urls if u and urlparse(u).hostname})


def main() -> int:
    ICONS.mkdir(exist_ok=True)
    for domain in domains():
        target = ICONS / f"{domain}.png"
        if target.exists() and "--refresh" not in sys.argv:
            continue
        request = urllib.request.Request(SERVICE.format(domain=domain), headers={"User-Agent": "Mozilla/5.0"})
        try:
            with urllib.request.urlopen(request, timeout=15) as response:
                target.write_bytes(response.read())
            print(f"saved   {domain}")
        except urllib.error.HTTPError as error:
            print(f"missing {domain} ({error.code})")

    # Typst can't check whether a file exists, so list the icons we have.
    # A file you drop in by hand (domain.png or domain.svg) is picked up too.
    index = {path.stem: path.name for path in sorted(ICONS.iterdir()) if path.suffix in (".png", ".svg") and not path.name.startswith("_")}
    (ICONS / "index.json").write_text(json.dumps(index, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
