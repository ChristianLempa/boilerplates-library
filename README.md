![Welcome](./.assets/library-banner.jpg)

This repository is my personal **Boilerplates template library**.

It contains a growing collection of templates for homelabs and self-hosted infrastructure, covering Docker Compose, Docker Swarm, Kubernetes, Helm, Terraform, Ansible, Bash, Python, and static files.

> I try to keep these templates up to date, but things change. If you find a broken template, outdated configuration, or any other issue, please open an issue here: [ChristianLempa/boilerplates-library/issues](https://github.com/ChristianLempa/boilerplates-library/issues).

## Service packages

Browse [`packages/`](packages/) by service or workflow. Each package has one `template.json` and one `files/` tree. It can contain several deployment options, related infrastructure resources, or maintenance tasks without requiring you to use all of them.

| Output | Location under `files/` |
| --- | --- |
| Package notes and prerequisites | `README.md` |
| Docker Compose | `deployment/compose.yaml` |
| Docker Swarm | `deployment/swarm.compose.yaml` |
| Helm chart values | `deployment/values.yaml` or `deployment/<component>.values.yaml` |
| Kubernetes resources | `kubernetes/` (grouped by subject in the generic Kubernetes package) |
| Terraform providers and resources | `terraform/*.tf` |
| Ansible playbooks and companion files | `ansible/` |
| Packer images and their build assets | `packer/<image>/` |
| Bash and Python utilities | `scripts/` |

## How To Use

These templates are meant to be used with the **Boilerplates application**, available at [christianlempa/boilerplates](https://github.com/christianlempa/boilerplates).

In Boilerplates, open the package for your service and review its `README.md`. Customize the variables and render the package, then use only the outputs you need. The generator can filter visible inputs to the file in view; a whole-package download still renders all files and can require inputs for other outputs. The README calls out files that belong together.

Before deploying anything, it is worth checking the generated files for ports, volumes, credentials, domains, image tags, provider settings, and other environment-specific values. Once everything looks correct, deploy the rendered files with the appropriate tool for that template.

For a Git library, set the source path to `packages`, or enable recursive discovery from the repository root. Packages retain one existing template slug each; additional slugs merged into them are no longer in the source tree. Customizations tied to a retired slug or a renamed variable need to be reapplied. Review the sync result before enabling delete-missing. A package that includes a draft output remains draft as a whole.

Helm values files keep chart names, repository URLs, and pinned chart versions in their header comments. The comments survive rendering and are tracked by Renovate. Use them to pick the chart and version, and supply the values file to Helm; it is not a Kubernetes manifest. Top-level manifest `config` and `file_metadata` are not supported; variable-level `config` remains supported.

Check these headers and manifest fields with `python3 tests/check_helm_metadata.py`.

Do not author `kind` or `kinds` in `template.json`. Both retired fields are silently ignored on portable manifest input regardless of value, and new exports omit them. Templates have no classifications; icons/colors are independently customizable, and tags remain free-form. Run `python3 tests/check_manifests.py` to check portable metadata.

Each `template.json` must declare `"schema": "boilerplates/template/v1"`. Template revisions are assigned by Boilerplates; `metadata.version` is no longer supported. Dependency versions stay in authored files or variable defaults. Core maintainers with private docs access can see the [canonical manifest reference](docs/app/features/templates/format.md) after `git submodule update --init docs`.

### Additional authored-file conventions

These are example filenames, not required entrypoints:

| Workflow | Example under `files/` |
| --- | --- |
| Terragrunt | `terragrunt.hcl` |
| Nomad | `main.nomad.hcl` |
| AWS CloudFormation | `main.yaml` with AWS resource types |
| Bicep | `main.bicep` |
| Nix | `default.nix` |
| Just | `justfile` |
| Make | `Makefile` |
| Task | `Taskfile.yaml` |
| Agent Skill | `SKILL.md` with nonempty string `name` and `description` frontmatter |
| Agent Instructions | nonempty `AGENTS.md` or `CLAUDE.md` |
| MCP Configuration | JSON with a nonempty, structurally valid `mcpServers` object |
| Markdown | an authored document such as `document.md` |

Authored files are inert source: importing a Template never executes its files or contacts configured URLs. Templates must not contain credentials or credential defaults.

### Template Variable Types

Boilerplates supports seven variable types:

- `str` — text
- `int` — whole number
- `float` — decimal number
- `bool` — true/false
- `enum` — one value from configured options
- `email` — validated email address
- `url` — validated URL with scheme and host

Defaults must be valid for the declared variable type. Use JSON integers for `int`; `float` accepts numeric values or strings parseable as decimals. Credentials are supplied only by the deployment environment, never as template inputs. Core maintainers with private docs access can see the [canonical template variable reference](docs/app/features/templates/variables.md) for the complete schema and rendering behavior.

## Deployment credentials and compatibility

Generated ZIPs and managed artifacts contain configuration and external references only. Templates no longer accept secret inputs or generate `.env` files, passwords, tokens, keys, or password hashes. Supply credentials through the deployment environment or a separate secret manager before running the generated configuration. Ordinary customization remains available.

This is a breaking library update: re-render existing templates with the new schema, remove obsolete secret inputs, and provision the external credentials required by the generated configuration. Older downloads and published files are not rewritten by this change; remove their credential files from managed output and rotate any exposed credentials.

## Contributing

Contributions are welcome. If you find a broken template, outdated configuration, missing feature, or anything else that should be improved, feel free to open an issue or submit a pull request.

If you want to contribute a new template or improve an existing one, keep the templates practical, reusable, and easy to adapt for real-world homelab and self-hosted setups.

### What Makes A Good Template

A good template should solve a real problem, be easy to understand, and be flexible enough to adapt to different environments. Clear variable names, sensible defaults, and straightforward rendered output go a long way.

Share a variable when the outputs use it for the same setting with the same constraints and default. Otherwise keep it in a section named for the output and use a distinct name if necessary. Keep companion files next to the files that reference them.

Try to avoid hardcoded secrets, overly opinionated values that only fit one setup, or unnecessary complexity. The best templates are practical starting points that people can use quickly and customize with confidence.

## License

This repository is licensed under the [MIT License](./LICENSE).

Feel free to use, copy, modify, and share the templates. If you improve something, contributions back to the repository are always welcome!
