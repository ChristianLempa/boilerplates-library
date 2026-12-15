"""Check that Renovate selects every Helm values file and reads its chart header."""

import json
from pathlib import Path
import re
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
config = json.loads((ROOT / "renovate.json").read_text(encoding="utf-8"))
manager = next(m for m in config["customManagers"] if m.get("datasourceTemplate") == "helm")
selectors = [re.compile(p) for p in manager["fileMatch"]]
# Renovate/JavaScript and Python use different named-capture syntax.
pattern = re.compile(manager["matchStrings"][0].replace("(?<", "(?P<"))


def values_files():
    packages = ROOT / "packages"
    if packages.is_symlink():
        raise SystemExit(f"{packages}: expected a real directory")
    for package in sorted(packages.iterdir()):
        deployment = package / "deployment"
        if package.is_symlink() or deployment.is_symlink():
            raise SystemExit(f"{deployment}: symlinks are not allowed")
        if not deployment.is_dir():
            continue
        for path in sorted(deployment.iterdir()):
            relative = path.relative_to(ROOT).as_posix()
            selected = any(selector.search(relative) for selector in selectors)
            if selected != bool(re.fullmatch(r"(?:.+\.)?values\.ya?ml", path.name)):
                raise SystemExit(f"{path}: Renovate Helm selector does not match the library layout")
            if selected:
                yield path


count = 0
for values in values_files():
    if values.is_symlink() or not values.is_file():
        raise SystemExit(f"{values}: expected a regular Helm values file")
    matches = pattern.finditer(values.read_text(encoding="utf-8"))
    header = next(matches, None)
    if header is None or next(matches, None) is not None:
        raise SystemExit(f"{values}: expected one Renovate-readable chart header")
    chart = header.groupdict()
    if not urlparse(chart["registryUrl"]).netloc or not chart["depName"] or not chart["currentValue"]:
        raise SystemExit(f"{values}: invalid Helm chart header")
    count += 1
if not count:
    raise SystemExit("No Helm values files found")
print(f"Checked {count} Helm values files and chart headers")
