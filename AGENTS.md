# Template library agent guide

## Scope and documentation

- This repository owns a curated portable Template collection, not the app or a deployment runtime. Read its README for collection layout and contribution conventions; executable validators own the accepted schema.
- `docs/` pins the private maintainer handbook. Start at `docs/README.md` and follow `docs/AGENTS.md` for documentation changes. Collection reasoning lives at `docs/library/authoring.md`; portable semantics live at `docs/app/features/templates/`. Do not duplicate schemas, supported-value lists or command inventories in docs.
- Work in the current checkout unless an existing issue and explicit branch preference justify otherwise. Preserve unrelated work; do not create issues, branches, commits, pushes or docs gitlink updates implicitly. The testing branch is not the stable collection.
- Public validation must work without the private handbook. When authorized, commit/push handbook changes before explicitly adopting their pinned commit here.

## Authoring rules

- Use the current portable manifest contract; do not author retired classifications, local revision labels or appliance-specific identity. Dependency versions belong in authored files or purposeful defaults.
- Never define credential inputs or credential-generating settings, author secrets into source/defaults, or generate credential environment files. Use native downstream secret references. A placeholder is valid only if the actual downstream format interprets it; Boilerplates does not inject or resolve secrets.
- For normal settings, prefer a clear title and useful placeholder. Add descriptions for non-obvious choices, and defaults only when intentional or requested; do not mechanically populate every field.
- Prefer the same product icon as existing Templates. Validate provider/color choices against the current app contract rather than inventing values.
- Render strings directly. Do not use inline boolean fallback expressions as string defaults; make required input explicit or use a deliberate conditional with understood render semantics.
- Follow the collection README's authored-file conventions without treating filenames as application classifications. Add ordinary regular source files as needed; permission/execution semantics remain downstream concerns.

## Verification

- Run `python3 tests/check_manifests.py` and `python3 tests/check_helm_metadata.py` for metadata changes. Validate complete affected bundles with the current app's shared importer for schema, variables, syntax, paths and bounds.
- Validate this checkout, not a synchronized cache or an older CLI configuration. Retired technology-specific validation commands are not the source of truth.
- Inspect representative rendered files and use relevant downstream syntax/policy checks before claiming usability. Successful rendering is not a deployment. Report skipped/unavailable checks and validate every affected bundle.
