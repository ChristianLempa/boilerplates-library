"""Check portable Template metadata without private documentation."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
manifests = sorted((ROOT / "packages").glob("*/template.json"))
assert manifests, "No service packages found"
assert set(manifests) == set(ROOT.glob("*/*/template.json")), "Template outside packages/"
slugs = set()
for path in manifests:
    manifest = json.loads(path.read_text())
    assert manifest.get("schema") == "boilerplates/template/v1", path
    assert not {"kind", "kinds"} & manifest.keys(), f"{path}: retired fields must not be authored"
    assert "version" not in manifest.get("metadata", {}), path
    assert isinstance(manifest.get("slug"), str) and manifest["slug"], path
    assert manifest["slug"] not in slugs, f"{path}: duplicate slug {manifest['slug']}"
    slugs.add(manifest["slug"])
    readme = path.parent / "files" / "README.md"
    assert readme.is_file() and readme.read_text().strip(), f"{path}: missing package README"
print(f"Checked portable metadata for {len(manifests)} service packages")
