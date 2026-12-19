![Welcome](./.assets/library-banner.jpg)

This repository is my personal **Boilerplates template library**.

It contains a growing collection of templates for homelabs and self-hosted infrastructure, covering Docker Compose, Docker Swarm, Kubernetes, Helm, Terraform, Ansible, Bash, Python, and static files.

> I try to keep these templates up to date, but things change. If you find a broken template, outdated configuration, or any other issue, please open an issue here: [ChristianLempa/boilerplates-library/issues](https://github.com/ChristianLempa/boilerplates-library/issues).

## Service packages

Browse [`packages/`](packages/) by service or workflow. Each directory is one Boilerplates template. Start with its `README.md` for prerequisites, deployment options and files that belong together. The files are already at their final relative paths.

| Output | Location under `packages/<service>/` |
| --- | --- |
| Package notes and prerequisites | `README.md` |
| Docker Compose | `docker/compose.yaml` |
| Docker Swarm | `docker/swarm.compose.yaml` |
| Helm chart values | `helm-release/values.yaml` or `helm-release/<component>.values.yaml` (`.yml` also works) |
| Kubernetes resources | `kubernetes/` (grouped by subject in the generic Kubernetes package) |
| Terraform providers and resources | `terraform/*.tf` |
| Ansible playbooks and companion files | `ansible/` |
| Packer images and their build assets | `packer/<image>/` |
| Bash and Python utilities | `scripts/` |

## How To Use

Use the [Boilerplates app or standalone CLI](https://github.com/christianlempa/boilerplates) with support for the `boilerplates/v4` template language and [nested README front matter](#authoring-a-package). In the app, set your Git Library source path to `packages` with recursive discovery off. Each service has one slug, exactly its directory name. For example, `packages/traefik/` uses `traefik` for Compose, Swarm and Helm.

Open a service, review its guide and customize the inputs. Filtering the form to a file doesn't limit a whole-package download: other outputs can still need values. Generate the package, then use just the deployment option and companion files you need.

From the root of a local checkout, you can also inspect a package offline and generate files interactively in a **new** directory:

```sh
boilerplates validate --json --strict ./packages/postgres
boilerplates use ./packages/postgres --source portable --output ./generated-postgres
```

Review ports, volumes, hostnames, image tags and provider settings before deploying. For Helm, select the chart, repository and version in the values file's header comments and pass the rendered file to Helm. It isn't a Kubernetes manifest. [Renovate](renovate.json) tracks those headers.

**Upgrading an existing library?** Update saved slug references to the exact service directory name. Don't just strip the tool suffix: the MySQL backup template now uses `mysql`, and cert-manager uses `cert-manager`. Git sync matches by slug, so it can create new templates and leave the old ones in place. Keep delete-missing off until you've reviewed the new entries and migrated saved references. A clean sync with delete-missing enabled can remove the old entries.

Update scripts and working directories: Compose, Swarm and their companion files moved from `deployment/` to `docker/`; Helm values moved to `helm-release/`. Compare saved overrides with the keys from `validate --json` before regenerating: a setting grouped under a feature may now have a dotted name. A package that includes a draft output remains draft as a whole.

## Authoring a package

Create one directory under `packages/`. Start `README.md` at the first byte with YAML front matter like this:

```markdown
---
boilerplates:
  slug: web-server
  name: Web Server
  draft: true
---
# Web Server

Run a web server on an available host port. Use `docker/compose.yaml`.
```

Use the lowercase service directory name as the slug. For example, `packages/web-server/` uses `web-server` whether it contains Docker files, Helm values or both. Changing an existing slug changes its Git sync identity, so treat a rename as a separate migration.

Use `boilerplates:` as the only top-level key. Don't add a version. Indent all metadata, including optional fields like `description` and `tags`, two spaces under that key. Write `slug`, `name` and `draft` on separate lines, with a capitalized display name and an explicit Boolean `draft`.

Keep the guide nonempty. The header identifies the package; only the body is rendered. Write prerequisites, companion paths and use steps in the guide. Keep maintainer notes and tests outside the service directory. Use regular UTF-8 files, no symlinks, separate manifest or enclosing payload directory.

Declare each input once per package. Put its type, default and constraints together in a file that uses it. Refer to the same key without repeating the declaration in other places, including other files. For example, in `docker/compose.yaml`:

```yaml
services:
  web:
    image: nginx:alpine
<%- if network.enabled | default(true) %>
    ports:
      <## @network.http_port Choose an unused host port. ##>
      - "<< int(network.http_port) | min(1) | max(65535) | default(8080) >>:80"
<%- endif %>
```

The app and CLI infer a **Network** switch and a bounded integer port. Turning the switch off omits the port mapping. Keep shared inputs unqualified in General; group only related features with dotted keys. Use `<% input … %>` for context that shouldn't emit a value. Defaults apply only to missing inputs; use numbers and Booleans without quotes for those types. An active input without a default needs an answer. The README body is also source, so an unguarded reference there can make an otherwise conditional input required.

Conditions must be Boolean. For an optional string, use a comparison such as `<%- if network.hostname | default("") != "" %>`. To iterate over comma-separated text, use `<%- for name in certificate.dns_names | split(',') %>`. For a bounded number with a fixed increment, use `<< int(dns.ttl) | min(60) | max(86400) | step(60) | default(3600) >>`.

Use typed inputs for numeric comparisons and arithmetic, for example `<% input int(logging.retention_days) | min(0) | default(0) %>`. A comparison with a number doesn't declare the input type. Booleans render as `true` or `false` directly; reserve `lower` for text.

For a volume name that follows the service name, show the suggested value in the form with a computed default. A saved empty string is an explicit answer, so keep the blank-name fallback at both the mount and the volume definition:

```yaml
services:
  << service_name | default("web") >>:
    image: nginx:alpine
    <% input storage.data_volume | default(service_name ~ "_data") %>
    volumes:
      - << storage.data_volume if storage.data_volume != "" else service_name ~ "_data" >>:/usr/share/nginx/html

volumes:
  << storage.data_volume if storage.data_volume != "" else service_name ~ "_data" >>:
```

### Input and section titles

Let Boilerplates generate sentence-case titles from input keys. For example, `network.http_port` appears as **HTTP port** under **Network**. Use **Network** throughout the collection, not a `Networking` override. The `tls` section already reads **TLS**, and `tls_enabled` reads **TLS enabled**.

Use `@label` when it adds meaning, expands an abbreviation or fixes a product spelling, such as **GPU** or **OpenAI compatible**. Put a section comment immediately before its first input, ahead of any field-specific help. Don't collect labels at the top of a file.

```jinja
<## @auth
@label Authentication
##>
<## Allow sign-in through an OpenID Connect provider. ##>
<% input auth.oidc_enabled | default(false) %>
```

A label changes only the displayed title. Keep the input key stable so saved values and CLI overrides still work. When removing a label, preserve any description, example, unit or whitespace trim in the comment.

### Whitespace in generated files

Keep indentation on the lines that produce output. For standalone conditions and loops, use `<%- if … %>`, `<%- else %>`, `<%- endif %>` and the same left trim on `for` and `endfor`. The minus removes whitespace **before** the tag, including the previous newline. Leave inline conditions as `<% … %>` when the surrounding spaces belong to the value.

A standalone `<% input … %>` or `<## … ##>` already consumes its own line. A following `<%- if … %>` can't trim through that metadata. Put the declaration above the surrounding key when it stays in the same scope:

```yaml
services:
  web:
    image: nginx:alpine
    <% input storage.mode: ["volume", "bind"] | default("volume") %>
    volumes:
      <%- if storage.mode == "bind" %>
      - /srv/web:/data
      <%- else %>
      - web-data:/data
      <%- endif %>
<%- if storage.mode == "volume" %>

volumes:
  web-data:
<%- endif %>
```

If the metadata needs to stay immediately before a guard, trim the **first** tag in that group: `<%- input … %>` or `<#-# Description. ##>` for a documentation comment. Keep conditional inputs inside their original guard.

Put a blank line separating an optional section **inside** that section, after its opening tag. Reserve `-%>` for cases where removing the following whitespace is intentional, such as a file that starts with an optional, unindented block. It can remove YAML or Python indentation. Render both branches and check the first and last lines, list items and multiline values.

### Additional authored-file conventions

These are example filenames, not required entrypoints:

| Workflow | Example relative to the package root |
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

## Docker input names

Use General for the service identity and essential application settings, such as `service_name`, `restart_policy`, `timezone` and `public_url`. Group the rest by what the user is configuring. For example, `network.http_port` publishes a host port, `traefik.hostname` names the public router, `security.uid` sets a process or file owner and `auth.oidc_client_id` identifies a login client. Only expose settings the image or configuration actually supports.

When migrating saved inputs, move `ports_http` to `network.http_port`, `container_timezone` to `timezone`, `traefik.host` to `traefik.hostname`, `database_name` to `database.name` and `volume_data_name` to `storage.data_volume`. For `storage.mode`, use `volume` instead of `local` and `bind` instead of `mount`. For SMTP, implicit TLS is `email.encryption=tls` (formerly `ssl`); `starttls` upgrades a plaintext connection. Review saved paths and volume names before starting a replacement container.

Share a key between Compose and Swarm only when the setting is shared. Keep separate overrides in the same section, for example `network.postgres_port` and `network.swarm_postgres_port`. Use `swarm.mode`, `swarm.replicas` and `swarm.node_hostname` for scheduling.

When upgrading to v4, check the volume name before recreating a service. Where a blank volume key previously selected a fallback, the form now suggests that name. A saved blank still selects the same fallback, and a custom name still wins. For example, PostgreSQL suggests `<service_name>-data` for Compose, but Uptime Kuma keeps `uptimekuma-data` even when you rename the service.

## Other deployment inputs

Use the same feature names across tools when they describe the same setting. In Helm, `service.type` selects the Kubernetes Service type, `ingress.hostname` names the public host and `storage.pvc_name` selects an existing claim. These are separate from Docker networking, router labels and volume names. Authentik and NetBox have independent `email.helm_*` overrides; Infisical shares its email settings with Compose.

When migrating saved inputs, compare the old and new names for the package with `validate --json`. For example, MySQL now uses `backup.directory` and `backup.retention_days`, and Docker’s Ansible playbook uses `network.parent`. Keep workload-specific values separate: `resources.cpu_limit` is shared by the Kubernetes Deployment and CronJob, while `resources.daemonset_cpu_limit` and `resources.statefulset_cpu_limit` are independent. Proxmox also separates image builds, VMs and containers, for example `network.packer_bridge`, `network.vm_bridge` and `network.lxc_bridge`.

## Deployment credentials

Importing or generating a template doesn't execute its scripts. Supply credentials through the deployment environment or a secret manager, never as template inputs, examples or defaults. Use external references the downstream tool actually resolves. For example, Boilerplates leaves `${DB_PASSWORD:?Set DB_PASSWORD}` for Compose to evaluate.

Existing downloads and deployments aren't rewritten. When replacing an older configuration, remove obsolete credential files from managed output and rotate any exposed credentials.

### Connecting services

- [ExcaliDash](packages/excalidash/) and [pgAdmin](packages/pgadmin/) support local accounts and optional OpenID Connect behind Traefik. Register the callback for the actual HTTPS hostname. A proxy login alone doesn't provision application accounts.
- [MongoDB](packages/mongodb/), [Redis](packages/redis/) and [Valkey](packages/valkey/) use native authentication and optional TLS. Put clients on a trusted network; these are not HTTP services.
- For a local model gateway, connect [Ollama](packages/ollama/) and [LiteLLM](packages/litellm/) on a dedicated private Docker network. Only the gateway should be reachable by other clients. [Mem0](packages/mem0/) can use a restricted LiteLLM key and separate chat and embedding aliases. Build its pinned upstream images and claim the first administrator before starting the API.

## Contributing

Contributions are welcome. If you find a broken template, outdated configuration, missing feature, or anything else that should be improved, feel free to open an issue or submit a pull request.

If you want to contribute a new template or improve an existing one, keep the templates practical, reusable, and easy to adapt for real-world homelab and self-hosted setups.

### Validate your checkout

Run these offline checks from the library root with **Python 3.9+** (standard library only). The [collection check](tests/check_manifests.py) also needs the **standalone Go CLI** from [Boilerplates](https://github.com/christianlempa/boilerplates) with support for `boilerplates/v4`. Omit `--cli` to use `boilerplates` on `PATH`. The [Helm metadata check](tests/check_helm_metadata.py) needs only Python.

```sh
python3 tests/check_manifests.py --cli /path/to/boilerplates
python3 tests/check_helm_metadata.py
```

For the [deployment checks](tests/check_deployments.py), also put Docker CLI with Compose v2 and `stack config`, [Mike Farah's yq v4](https://github.com/mikefarah/yq), Helm, Terraform and Packer on `PATH`. Compose must be installed as a system plugin or available as `docker-compose` on `PATH`. No daemon, server login, synchronized cache, private handbook or deployment credentials are required.

```sh
# All packages; omit --cli to use boilerplates on PATH.
python3 tests/check_deployments.py --cli /path/to/boilerplates

# Changed packages by directory, changed file or service slug.
python3 tests/check_deployments.py packages/n8n packages/bind9/docker/compose.yaml postgres
```

Both deployment commands include the collection and Helm metadata checks. The collection check runs `boilerplates validate --json --strict` on all service directories together. It rejects a README or CLI slug that doesn't exactly match the directory name and compares the reported paths to the checkout. Use `check_manifests.py --json` for the validated array of slugs, inferred inputs and paths in directory order. Selection limits only renders and downstream checks. For automation, pass changed paths under `packages/` as separate arguments; run the full check for shared changes or removed packages. A failed check, unknown package or missing required tool exits nonzero.

The gate writes each render to a fresh temporary directory outside the checkout. It supplies ordinary example inputs where required defaults are missing and exercises [explicit variants](tests/deployment_variants.json). Add a variant when a change depends on a particular combination of inputs. The checks cover companion paths, Docker configuration with and without required external inputs, Kubernetes YAML, Helm values, Terraform syntax and Packer syntax. Helm uses a local reader chart, not the upstream chart. Terraform evaluates only an isolated TXT string, not a package module. No package scripts, provider initialization, chart downloads or deployments run. Review your actual inputs, external dependencies and upstream compatibility before deploying.

### What Makes A Good Template

A good template should solve a real problem, be easy to understand, and be flexible enough to adapt to different environments. Clear variable names, sensible defaults, and straightforward rendered output go a long way.

Share one input when outputs use it for the same setting. Keep inputs separate when users need independent values or when the constraints differ. Group related inputs by purpose; don't give each setting or resource its own section unless it needs a separate toggle or dependency.

Keep [input and section titles](#input-and-section-titles) short and free of decorative separators. For a shared local Terraform resource label, use `resource_name`. Name service-side inputs after the objects they represent. Keep companion files next to the files that reference them.

Try to avoid hardcoded secrets, overly opinionated values that only fit one setup, or unnecessary complexity. The best templates are practical starting points that people can use quickly and customize with confidence.

## License

This repository is licensed under the [MIT License](./LICENSE).

Feel free to use, copy, modify, and share the templates. If you improve something, contributions back to the repository are always welcome!
