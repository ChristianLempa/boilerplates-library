# Template library agent guide

## Scope and documentation

- This repository owns a curated portable Template collection, not the app or a deployment runtime. Read its README for collection layout and contribution conventions; executable validators own the accepted schema.
- `docs/` pins the private maintainer handbook. Start at `docs/README.md` and follow `docs/AGENTS.md` for documentation changes. See [library authoring](docs/library/authoring.md), [portable format](docs/app/features/templates/format.md) and [CLI workflows](docs/app/command-line.md). Do not duplicate schemas, supported-value lists or command inventories in docs.
- Work in the current checkout unless an existing issue and explicit branch preference justify otherwise. Preserve unrelated work; do not create issues, branches, commits, pushes or docs gitlink updates implicitly. The testing branch is not the stable collection.
- Public validation must work without the private handbook. When authorized, commit/push handbook changes before explicitly adopting their pinned commit here.

## Authoring rules

- Use the [package layout](README.md#authoring-a-package): `packages/<service>/README.md` starts with YAML front matter. Nest all metadata two spaces under the sole top-level key `boilerplates:` without a version. Use `<service>` as the slug, without a deployment or tool suffix. Preserve the capitalized name and explicit draft status. Keep files at their final paths. Dependency versions belong in source, not template identity.
- Keep existing upstream slugs stable unless the maintainer explicitly requests a migration. For a migration, check for collisions across the collection and review Git sync identity and delete-missing behavior before publishing.
- Define inputs in source, never in separate schemas. Prefer General for shared settings and dotted sections for real features. Guard the output as well as the inputs. Keep the README guide free of unintended input references. Review saved keys and deployment variants whenever a key or default changes.
- Never define credential inputs or credential-generating settings, author secrets into source/defaults, or generate credential environment files. Use native downstream secret references. A placeholder is valid only if the actual downstream format interprets it; Boilerplates does not inject or resolve secrets.
- Use documentation comments for non-obvious choices. Give a helpful `@example` when the user must decide, and a typed default only when intentional. Preserve `false` and `0` as real choices.
- Prefer the same product icon as existing Templates. Validate provider/color choices against the current app contract rather than inventing values.
- Render strings directly. Do not use inline boolean fallback expressions as string defaults; make required input explicit or use a deliberate conditional with understood render semantics.
- Follow the collection README's authored-file conventions without treating filenames as application classifications. Add ordinary regular source files as needed; permission/execution semantics remain downstream concerns.

## Verification

- Follow [Validate your checkout](README.md#validate-your-checkout) with a standalone CLI that supports nested front matter, not a synchronized cache. `tests/check_manifests.py` uses `--cli` or `boilerplates` on PATH for collection-wide strict validation. `tests/check_helm_metadata.py` independently checks Renovate coverage and headers with Python alone.
- Run `tests/check_deployments.py` for changed services, or the full collection for shared changes and removals. It includes both checks above. Extend [deployment variants](tests/deployment_variants.json) to exercise changed branches and independent values.
- Inspect representative rendered files and use relevant downstream syntax/policy checks before claiming usability. Successful rendering is not a deployment. Report skipped/unavailable checks and validate every affected bundle.
