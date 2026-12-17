"""Check library layout and compare Git identities with the portable CLI inventory."""

import argparse
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
PACKAGES = ROOT / "packages"


def require_directory(path):
    if path.is_symlink() or not path.is_dir():
        raise SystemExit(f"{path}: expected a real directory, not a symlink")


def readme_parts(path):
    if path.is_symlink() or not path.is_file():
        raise SystemExit(f"{path}: expected a regular file, not a symlink")
    with path.open(encoding="utf-8-sig") as guide:
        if guide.readline() != "---\n":
            return "", False
        header = []
        for line in guide:
            if line == "---\n":
                return "".join(header), any(line.strip() for line in guide)
            header.append(line)
    return "".join(header), False


def check_locations(directory):
    for entry in directory.iterdir():
        # Discovery stops at a service root. Nested guides there are output files.
        if entry.name == ".git" or entry in (ROOT / "docs", PACKAGES):
            continue
        if entry.name == "template.json":
            raise SystemExit(f"{entry}: obsolete manifest")
        if entry.name == "README.md":
            header, _ = readme_parts(entry)
            if re.search(r"""(?:^|[{,])[ \t]*["']?boilerplates["']?[ \t]*:""", header, re.M):
                raise SystemExit(f"{entry}: template outside packages/<service>/")
        elif not entry.is_symlink() and entry.is_dir():
            check_locations(entry)


def check_package(package, result):
    path = package / "README.md"
    header, has_body = readme_parts(path)
    # The CLI validates YAML but accepts an unmarked local folder or a missing
    # slug. Require the collection's block layout and explicit identity fields.
    if not re.fullmatch(r"boilerplates:\n(?:  .*\n|\n)+", header) or not has_body:
        raise SystemExit(f"{path}: expected nested boilerplates: front matter and a nonempty guide")
    fields = {key: re.split(r"[ \t]+#", value, 1)[0].strip()
              for key, value in re.findall(r"^  (slug|name|draft):[ \t]+(.+)$", header, re.M)}
    if fields.get("draft") not in ("true", "false"):
        raise SystemExit(f"{path}: specify draft: true or draft: false")
    if not fields.get("name", "").lstrip("'\"")[:1].isupper():
        raise SystemExit(f"{path}: display name must start with a capital letter")
    slug = package.name
    if fields.get("slug") not in (slug, f"'{slug}'", f'"{slug}"'):
        raise SystemExit(f"{path}: explicit slug must match the package directory {slug!r}")
    if result["slug"] != slug:
        raise SystemExit(f"{path}: CLI slug {result['slug']!r} differs from package directory {slug!r}")
    for group in result["variables"] or []:
        title = group.get("title") or ""
        if any(c in title for c in "·•‧∙–—"):
            raise SystemExit(f"{path}: decorative separator in group title {title!r}")

    files = set()
    for entry in package.rglob("*"):
        if entry.is_symlink() or entry.name == ".git":
            raise SystemExit(f"{entry}: unexpected link or Git entry")
        if entry.is_file():
            files.add(entry.relative_to(package).as_posix())
        elif not entry.is_dir():
            raise SystemExit(f"{entry}: expected a regular file or directory")
    if files != set(result["files"]) or len(files) != len(result["files"]):
        raise SystemExit(f"{package}: CLI paths differ from the package files")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cli", default="boilerplates", help="standalone Go CLI executable")
    parser.add_argument("--json", action="store_true", help="emit validated inventory in directory order")
    args = parser.parse_args()

    require_directory(PACKAGES)
    packages = sorted(PACKAGES.iterdir())
    if not packages:
        raise SystemExit("No service packages found")
    for package in packages:
        require_directory(package)
        if (package / "files").is_dir():
            raise SystemExit(f"{package}: put files at their final paths without a files/ wrapper")
        if (package / "deployment").is_dir():
            raise SystemExit(f"{package}: put Docker files in docker/ and Helm values in helm-release/")
    check_locations(ROOT)

    report = subprocess.run([args.cli, "validate", "--json", "--strict", *packages],
                            check=True, stdout=subprocess.PIPE).stdout
    results = json.loads(report)
    if not isinstance(results, list) or len(results) != len(packages):
        raise SystemExit("Expected one CLI validation result per service package")
    for package, result in zip(packages, results):
        check_package(package, result)
    if args.json:
        sys.stdout.buffer.write(report)
    else:
        print(f"Checked layout and portable source for {len(packages)} service packages")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError) as error:
        raise SystemExit(f"Library check failed: {error}") from error
