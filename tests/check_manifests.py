"""Check portable Template metadata without private documentation."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
manifests = sorted(ROOT.glob("*/*/template.json"))
assert manifests, "No templates found"
for path in manifests:
    manifest = json.loads(path.read_text())
    assert manifest.get("schema") == "boilerplates/template/v1", path
    assert not {"kind", "kinds"} & manifest.keys(), f"{path}: retired fields must not be authored"
    assert "version" not in manifest.get("metadata", {}), path
    assert isinstance(manifest.get("slug"), str) and manifest["slug"], path
    assert (path.parent / "files").is_dir(), path
print(f"Checked portable metadata for {len(manifests)} Templates")
