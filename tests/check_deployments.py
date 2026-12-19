"""Render this checkout and exercise downstream readers, never deployment actions."""

import argparse
import base64
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

TESTS = Path(__file__).resolve().parent
ROOT = TESTS.parent
PACKAGES = ROOT / "packages"

# Allowlisted for Docker only. Never copy the caller's environment or let a package
# choose process settings (PATH, DOCKER_HOST, etc.) through interpolation names.
DOCKER_INPUTS = """
ARCANE_AGENT_TOKEN ARCANE_ENCRYPTION_KEY ARCANE_JWT_SECRET ARCANE_OIDC_CLIENT_SECRET
AUTHENTIK_BOOTSTRAP_PASSWORD AUTHENTIK_SECRET_KEY AUTH_SECRET AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY AZURE_CLIENT_ID AZURE_CLIENT_SECRET BIND_TSIG_KEY_FILE
BOUNCER_KEY_TRAEFIK CF_DNS_API_TOKEN CMK_PASSWORD DATABASE_PASSWORD DATASOURCES_POSTGRES_PASSWORD
DB_CONNECTION_URI DNS_SERVER_ADMIN_PASSWORD DO_AUTH_TOKEN EMAIL_PASSWORD ENCRYPTION_KEY
ENROLL_KEY ENVIRONMENT_DATABASE_PASSWORD ENVIRONMENT_JWT_SECRET EXCALIDASH_API_KEY_HASH_PEPPER
EXCALIDASH_CSRF_SECRET EXCALIDASH_JWT_SECRET EXCALIDASH_OIDC_CLIENT_SECRET EXCALIDASH_SWARM_URL
GITLAB_OIDC_CLIENT_SECRET
GITLAB_ROOT_PASSWORD GITLAB_RUNNER_CONFIG_FILE GITLAB_SMTP_PASSWORD GIT_TOKEN GODADDY_API_KEY
GODADDY_API_SECRET GRAFANA_DB_PASSWORD GRAFANA_OAUTH_CLIENT_SECRET INFLUXDB_INIT_ADMIN_TOKEN
INFLUXDB_INIT_PASSWORD JWT_SECRET KOMODO_DATABASE_PASSWORD KOMODO_JWT_SECRET LICENSE_KEY
LITELLM_DATABASE_PASSWORD LITELLM_DATABASE_URL LITELLM_MASTER_KEY LITELLM_OIDC_CLIENT_SECRET
LITELLM_PROVIDER_API_KEY LITELLM_SALT_KEY LITELLM_UI_PASSWORD MARIADB_PASSWORD MARIADB_ROOT_PASSWORD
MEM0_DATABASE_PASSWORD MEND_RNV_GITLAB_PAT MEND_RNV_LICENSE_KEY MEND_RNV_WEBHOOK_SECRET
MONGODB_APP_PASSWORD_PATH MONGODB_APP_USERNAME MONGODB_ROOT_PASSWORD_PATH MONGODB_ROOT_USERNAME
MONGODB_TLS_CA_PATH MONGODB_TLS_CERT_KEY_PATH
MYSQL_PASSWORD MYSQL_ROOT_PASSWORD_PATH N8N_ENCRYPTION_KEY NAMECHEAP_API_KEY NETBIRD_CONFIG_FILE
NETBOX_SECRET_KEY NETCUP_API_KEY NETCUP_API_PASSWORD NETCUP_CUSTOMER_NUMBER NEXTCLOUD_ADMIN_PASSWORD
OAUTH_CLIENT_SECRET OPENAI_API_KEY OVH_APPLICATION_KEY OVH_APPLICATION_SECRET OVH_CONSUMER_KEY
PGADMIN_DEFAULT_EMAIL PGADMIN_DEFAULT_PASSWORD PGADMIN_OIDC_CLIENT_SECRET PORKBUN_API_KEY
PORKBUN_SECRET_API_KEY POSTGRES_PASSWORD REDIS_ACL_FILE REDIS_PASSWORD REDIS_TLS_CA_FILE
REDIS_TLS_CERT_FILE REDIS_TLS_KEY_FILE REDIS_URL SEMAPHORE_ACCESS_KEY_ENCRYPTION
SEMAPHORE_ADMIN_PASSWORD SMTP_PASSWORD TUNNEL_TOKEN TWINGATE_ACCESS_TOKEN TWINGATE_REFRESH_TOKEN
VALKEY_ACL_FILE VALKEY_TLS_CA_FILE VALKEY_TLS_CERT_FILE VALKEY_TLS_KEY_FILE WEBHOOK_SECRET WEBPASSWORD
""".split()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def equal(actual, expected, field):
    require(actual == expected, f"{field}: expected {expected!r}, got {actual!r}")


def text(path):
    return path.read_text(encoding="utf-8")


class Tools:
    def __init__(self, scratch):
        self.scratch = scratch
        self.env = {
            "PATH": os.pathsep.join(p for p in os.get_exec_path() if os.path.isabs(p)),
            "HOME": str(scratch), "TMPDIR": str(scratch), "CHECKPOINT_DISABLE": "1",
            "DOCKER_HOST": f"unix://{scratch}/unused.sock", "COMPOSE_DISABLE_ENV_FILE": "1",
            "KUBECONFIG": os.devnull, "HELM_NO_PLUGINS": "1",
        }
        # Docker Desktop and Homebrew may expose Compose on PATH only. Do not
        # expose ~/.docker/config.json just to discover the CLI plugin.
        plugin = shutil.which("docker-compose", path=self.env["PATH"])
        if plugin:
            plugins = scratch / ".docker/cli-plugins"
            plugins.mkdir(parents=True)
            (plugins / "docker-compose").symlink_to(plugin)
        self.docker = {key: str(scratch / key) if key.endswith(("_FILE", "_PATH")) else "inert"
                       for key in DOCKER_INPUTS}

    def run(self, *args, stdin="", inputs=None, missing=None):
        env = self.env.copy()
        if inputs:
            env.update(inputs)
        if missing:
            del env[missing]
        try:
            result = subprocess.run(args, cwd=self.scratch, env=env, input=stdin,
                                    capture_output=True, text=True, timeout=30)
        except FileNotFoundError as error:
            raise ValueError(f"install {args[0]} on PATH or check --cli (see README)") from error
        command = " ".join(map(str, args))
        if missing:
            require(result.returncode > 0 and missing in result.stderr,
                    f"{command}: expected rejection naming absent {missing}; got {result.stderr}")
        elif result.returncode:
            hint = " (requires Docker Compose v2; see README)" if args[:2] == ("docker", "compose") else ""
            raise ValueError(f"{command} failed ({result.returncode}){hint}: {result.stderr or result.stdout}")
        return result.stdout

    def yaml(self, source):
        # Mike Farah yq v4: collect multi-document Kubernetes streams too.
        return json.loads(self.run("yq", "eval-all", "-o=json", "-I=0", "[.]", "-", stdin=source))

    def helm(self, path):
        # Only this fixed chart is evaluated. Package files are values, never templates.
        chart = self.scratch / "reader"
        if not chart.exists():
            (chart / "templates").mkdir(parents=True)
            (chart / "Chart.yaml").write_text("apiVersion: v2\nname: reader\nversion: 0.1.0\n")
            (chart / "values.yaml").write_text("{}\n")
            (chart / "templates/config.yaml").write_text(
                "apiVersion: v1\nkind: ConfigMap\nmetadata:\n  name: reader\n"
                "data:\n  values: {{ .Values | toJson | quote }}\n")
        self.run("helm", "lint", chart, "-f", path)
        rendered = self.run("helm", "template", "offline", chart, "-f", path)
        config, = self.yaml(rendered)
        values = json.loads(config["data"]["values"])
        require(values, f"{path}: no Helm values")
        return values


def basic_inputs(items):
    examples = {"bool": False, "int": 1, "float": 1.5, "email": "dev@example.org",
                "url": "https://example.org", "str": "example", "list": ["example"]}
    result = {}
    for item in items:
        # Leave defaults (including false, zero and empty strings) to the renderer.
        if not item.get("required"):
            continue
        config = item.get("config") or {}
        kind = item["type"]
        if kind == "enum":
            value = config["options"][0]
        elif kind == "str":
            value = config.get("placeholder") or examples[kind]
        elif kind in ("int", "float"):
            value = config.get("min", examples[kind])
            value = min(value, config.get("max", value))
        else:
            value = examples[kind]
        result[item["name"]] = value
    return result


def render(tools, cli, package, output, inputs, expected):
    args = [cli, "use", package, "--source", "portable", "--non-interactive", "--output", output]
    for name, value in inputs.items():
        args.extend(["--var", f"{name}={value if isinstance(value, str) else json.dumps(value)}"])
    tools.run(*args)
    files = {path.relative_to(output) for path in output.rglob("*") if path.is_file()}
    require(files == expected, f"rendered paths: missing {expected - files}, extra {files - expected}")
    guide = text(output / "README.md")
    if guide.startswith(("---\n", "\ufeff---\n")):
        header, _, _ = text(package / "README.md").removeprefix("\ufeff").partition("\n---\n")
        require(not guide.removeprefix("\ufeff").startswith(header + "\n---\n"),
                "README.md: package metadata leaked into rendered guide")
    for link in re.findall(r"\]\(([^):#\s]+)\)", guide):
        target = Path(link)
        require(not target.is_absolute() and ".." not in target.parts and (output / target).exists(),
                f"README.md: invalid package link {link}")


def compose(tools, path, package, values):
    src, = tools.yaml(text(path))
    require("include" not in src, f"{path}: offline checks cannot load includes")
    for service in src["services"].values():
        unsupported = service.keys() & {"extends", "env_file", "label_file", "provider", "build"}
        require(not unsupported, f"{path}: refusing external inputs: {unsupported}")
        for mount in service.get("volumes", []):
            source = mount.split(":", 1)[0] if isinstance(mount, str) else mount.get("source", "")
            if source.startswith("."):
                # Writable state directories are created at runtime, not shipped companions.
                if (package, source) in {("homeassistant", "./config"), ("teleport", "./data")}:
                    continue
                require(".." not in Path(source).parts and (path.parent / source).exists(),
                        f"{path}: missing mounted companion {source}")
    for config in src.get("configs", {}).values():
        if "file" in config:
            file = config["file"]
            require(file.startswith("./") and "$" not in file and ".." not in Path(file).parts
                    and (path.parent / file).is_file(), f"{path}: expected a packaged config file: {file}")
    for secret in src.get("secrets", {}).values():
        if "file" in secret:
            ref = re.fullmatch(r"\$\{([A-Z][A-Z0-9_]*(?:_FILE|_PATH)):\?[^}]*\}", secret["file"])
            require(ref and ref[1] in tools.docker, f"{path}: expected an allowlisted secret file reference")
    swarm = path.name == "swarm.compose.yaml"
    if swarm:
        args = ["docker", "stack", "config", "--compose-file", path]
        model, = tools.yaml(tools.run(*args, inputs=tools.docker))
    else:
        args = ["docker", "compose", "--env-file", os.devnull, "-p", "offline", "-f", path,
                "config", "--format", "json"]
        model = json.loads(tools.run(*args, inputs=tools.docker))
    # Pin obligations independently of what the rendered file happens to request.
    absent = []
    if package == "n8n" and not swarm:
        absent.append("N8N_ENCRYPTION_KEY")
        if values["database.type"] == "postgres":
            absent.append("DATABASE_PASSWORD")
    elif package == "postgres":
        absent.append("DATABASE_PASSWORD" if swarm else "POSTGRES_PASSWORD")
    elif package == "nextcloud":
        absent.append("NEXTCLOUD_ADMIN_PASSWORD")
        absent.append(f"{values['database.type'].upper()}_PASSWORD" if swarm else "DATABASE_PASSWORD")
    elif package == "bind9" and values["dns.tsig_enabled"]:
        absent.append("BIND_TSIG_KEY_FILE")
    elif package == "netbird":
        absent.append("NETBIRD_CONFIG_FILE")
    elif package == "cloudflare":
        absent.append("TUNNEL_TOKEN")
    elif package == "mysql":
        absent.append("MYSQL_ROOT_PASSWORD_PATH")
    elif package in ("redis", "valkey"):
        prefix = package.upper()
        absent.append(f"{prefix}_ACL_FILE")
        if values["tls.enabled"]:
            absent.extend(f"{prefix}_TLS_{part}_FILE" for part in ("CERT", "KEY", "CA"))
    elif package == "mongodb":
        absent.extend(["MONGODB_ROOT_USERNAME", "MONGODB_ROOT_PASSWORD_PATH",
                       "MONGODB_APP_USERNAME", "MONGODB_APP_PASSWORD_PATH"])
        if values["tls.enabled"]:
            absent.extend(["MONGODB_TLS_CERT_KEY_PATH", "MONGODB_TLS_CA_PATH"])
    elif package == "pgadmin":
        absent.append("PGADMIN_DEFAULT_EMAIL")
        if not swarm:
            absent.append("PGADMIN_DEFAULT_PASSWORD")
            if values["traefik.enabled"] and values["auth.oidc_enabled"]:
                absent.append("PGADMIN_OIDC_CLIENT_SECRET")
    elif package == "excalidash":
        if not swarm:
            absent.extend(["EXCALIDASH_JWT_SECRET", "EXCALIDASH_CSRF_SECRET", "EXCALIDASH_API_KEY_HASH_PEPPER"])
            if values["auth.oidc_enabled"]:
                absent.append("EXCALIDASH_OIDC_CLIENT_SECRET")
        elif not values["traefik.enabled"] and not values["auth.oidc_enabled"]:
            absent.append("EXCALIDASH_SWARM_URL")
    elif package == "litellm":
        absent.append("LITELLM_MASTER_KEY")
        if values["provider"] != "ollama":
            absent.append("LITELLM_PROVIDER_API_KEY")
        if values["database.mode"] != "none":
            absent.append("LITELLM_SALT_KEY")
            if values["database.mode"] == "bundled":
                absent.extend(["POSTGRES_PASSWORD", "LITELLM_DATABASE_PASSWORD"])
            else:
                absent.append("LITELLM_DATABASE_URL")
            if values["auth.bootstrap_enabled"]:
                absent.append("LITELLM_UI_PASSWORD")
            if values["traefik.enabled"] and values["auth.oidc_enabled"]:
                absent.append("LITELLM_OIDC_CLIENT_SECRET")
    elif package == "mem0":
        absent.extend(["MEM0_DATABASE_PASSWORD", "JWT_SECRET", "OPENAI_API_KEY"])
        if not values["database.external"]:
            absent.append("POSTGRES_PASSWORD")
    for key in absent:
        tools.run(*args, inputs=tools.docker, missing=key)
    if package == "nextcloud":
        override = {**tools.docker, "NEXTCLOUD_ADMIN_USER": "external-owner"}
        result = tools.run(*args, inputs=override)
        resolved = tools.yaml(result)[0] if swarm else json.loads(result)
        equal(resolved["services"]["nextcloud-app"]["environment"]["NEXTCLOUD_ADMIN_USER"],
              "external-owner", f"{path.name} admin override")
    return model


def check_n8n(compose_model, stack, v):
    env = compose_model["services"]["n8n"]["environment"]
    postgres = v["database.type"] == "postgres"
    equal(env.get("DB_TYPE"), "postgresdb" if postgres else None, "Compose DB_TYPE")
    if postgres:
        equal(env["DB_POSTGRESDB_HOST"], v["database.host"], "Compose database host")
    queue = v["queue.enabled"]
    internal = queue and not v["queue.redis_external"]
    database = queue or v["database.swarm_enabled"]
    services = stack["services"]
    if v["traefik.swarm_enabled"] and not v["traefik.enabled"]:
        direct = compose_model["services"]["n8n"]
        equal(int(direct["ports"][0]["published"]), v["network.http_port"], "direct Compose port")
        equal(services["n8n"]["environment"]["N8N_HOST"], v["traefik.swarm_hostname"], "Swarm router")
        require("N8N_HOST" not in env, "Swarm router must not change Compose")
    equal("redis" in services, internal, "bundled Redis")
    equal("redis_data" in stack["volumes"], internal, "Redis storage")
    equal("n8n-worker" in services, queue and v["queue.embedded_worker"], "worker")
    files = {"N8N_ENCRYPTION_KEY_FILE": v["security.encryption_key_secret_name"]}
    if database:
        files["DB_POSTGRESDB_PASSWORD_FILE"] = v["database.swarm_password_secret_name"]
    equal(set(stack["secrets"]), set(files.values()), "external secret names")
    for key in files.values():
        require(stack["secrets"][key]["external"], f"{key} must be external")
    for name in ("n8n", "n8n-worker"):
        if name == "n8n-worker" and name not in services:
            continue
        service = services[name]
        if name == "n8n-worker":
            require(service["command"] in ("worker", ["worker"]), "worker must run the worker command")
        env = service["environment"]
        mounted = {s["source"] if isinstance(s, dict) else s for s in service["secrets"]}
        equal(mounted, set(files.values()), f"{name} secret mounts")
        for field, key in files.items():
            equal(env[field], f"/run/secrets/{key}", f"{name} {field}")
        equal(env.get("DB_TYPE"), "postgresdb" if database else None, f"{name} DB_TYPE")
        for field, key in (("HOST", "host"), ("PORT", "port"), ("DATABASE", "name"), ("USER", "user")):
            expected = str(v[f"database.swarm_{key}"]) if database else None
            equal(env.get(f"DB_POSTGRESDB_{field}"), expected, f"{name} database {field}")
        equal(env.get("EXECUTIONS_MODE"), "queue" if queue else None, f"{name} mode")
        host = "redis" if internal else v["queue.redis_host"]
        port = 6379 if internal else v["queue.redis_port"]
        equal(env.get("QUEUE_BULL_REDIS_HOST"), host if queue else None, f"{name} Redis host")
        equal(env.get("QUEUE_BULL_REDIS_PORT"), str(port) if queue else None, f"{name} Redis port")


def check_postgres(compose_model, stack, v):
    for prefix, model in (("", compose_model), ("swarm_", stack)):
        service = model["services"][v["service_name"]]
        if v["storage.mode"] != "bind":
            volume = v["service_name"] + "-data"
            if not prefix:
                volume = v.get("storage.data_volume") or volume
            equal(set(model["volumes"]), {volume}, "PostgreSQL data volume")
            data, = service["volumes"]
            equal((data["source"], data["target"]), (volume, "/var/lib/postgresql"), "PostgreSQL data mount")
        env = service["environment"]
        equal(env.get("POSTGRES_HOST_AUTH_METHOD"), v["auth.host_auth_method"] or None, "host auth")
        equal(env["POSTGRES_INITDB_ARGS"], v["database.initdb_args"], "initdb flags")
        if prefix:
            host = v["swarm.node_hostname"]
            constraints = service["deploy"].get("placement", {}).get("constraints", [])
            equal(constraints, [f"node.hostname == {host}"] if host else [], "Swarm placement")
        if v[f"network.{prefix}mode"] == "host":
            require(not service.get("ports"), "host mode must not publish ports")
            if prefix:
                equal(set(service["networks"]), {"host"}, "Swarm host attachment")
                require(model["networks"]["host"]["external"], "Swarm host must be external")
            else:
                equal(service["network_mode"], "host", "Compose network mode")
            continue
        network = v["network.name"]
        equal(set(service["networks"]), {network}, "network attachment")
        definition = model["networks"][network]
        equal(bool(definition.get("external")), v["network.external"], "external network")
        if not v["network.external"]:
            equal(definition["driver"], "overlay" if prefix else "bridge", "network driver")
        port, = service["ports"]
        equal((int(port["published"]), port["target"]), (v[f"network.{prefix}postgres_port"], 5432), "ports")


def check_bind(tools, docker, model, v):
    mounts = {m["target"]: m for m in model["services"]["bind9"]["volumes"]}
    config = text(docker / "config/named.conf")
    zones = text(docker / "config/named.conf.zones")
    primary = text(docker / "zones/db.primary.zone")
    require('include "/etc/bind/named.conf.zones";' in config, "missing zone include")
    require('file "/var/lib/bind/db.primary.zone";' in zones, "wrong primary zone path")
    domain = v["dns.domain"]
    require(f'zone "{domain}"' in zones and f"SOA ns1.{domain}." in primary, "zone/SOA mismatch")
    equal("dnssec-policy default;" in zones, bool(v["dns.dnssec_enabled"]), "DNSSEC")
    tsig = bool(v["dns.tsig_enabled"])
    equal('include "/etc/bind/tsig.key";' in config, tsig, "TSIG include")
    equal(zones.count('key "tsig-transfer-key"'), 2 if tsig else 0, "TSIG grants")
    equal("/etc/bind/tsig.key" in mounts, tsig, "TSIG mount")
    if tsig:
        key = mounts["/etc/bind/tsig.key"]
        equal((key["source"], key["read_only"]), (tools.docker["BIND_TSIG_KEY_FILE"], True), "TSIG key")
    mode = v["storage.mode"]
    if mode == "package":
        require("/etc/bind" not in mounts, "do not mask image zone files")
        for name in ("named.conf", "named.conf.zones"):
            mount = mounts[f"/etc/bind/{name}"]
            equal((mount["source"], mount["read_only"]), (str(docker / "config" / name), True), name)
        zone = mounts["/var/lib/bind"]
        equal((zone["source"], zone.get("read_only", False)), (str(docker / "zones"), False), "zones")
        equal(mounts["/var/cache/bind"]["type"], "volume", "cache")
        return
    for folder, target in (("config", "/etc/bind"), ("zones", "/var/lib/bind"), ("cache", "/var/cache/bind")):
        mount = mounts[target]
        if mode == "bind":
            equal(mount["source"], f"{v['storage.base_path']}/{folder}", target)
        else:
            volume = model["volumes"][mount["source"]]
            options = volume.get("driver_opts", {})
            equal(options.get("type"), "nfs" if mode == "nfs" else None, target)
            if mode == "nfs":
                equal(options["device"], f":{v['storage.nfs_path']}/{folder}", target)
                require(f"addr={v['storage.nfs_server']}," in options["o"], "wrong NFS server")


def check_netcup(kube, helm, v):
    secret = kube["webhook-netcup-secret.yaml"]
    spec = secret["spec"]
    equal(secret["kind"], "ExternalSecret", "Netcup credential source")
    equal(spec["secretStoreRef"]["name"], v["netcup.secret_store_name"], "secret store")
    equal(spec["target"]["name"], v["netcup.secret_name"], "target Secret")
    keys = {"customer-number", "api-key", "api-password"}
    equal({d["secretKey"] for d in spec["data"]}, keys, "Netcup keys")
    for entry in spec["data"]:
        equal(entry["remoteRef"]["key"], v["netcup.remote_secret_key"], "remote key")
        equal(entry["remoteRef"]["property"], entry["secretKey"], "remote property")
    equal(helm["values.yaml"]["crds"]["enabled"], v["helm.crds_enabled"], "cert-manager CRDs")
    chart = helm["netcup.values.yaml"]
    equal(chart["certManager"]["serviceAccountName"], v["access.service_account_name"], "service account")
    equal(chart["groupName"], v["netcup.group_name"], "Helm webhook group")
    equal(chart["certManager"]["namespace"], "cert-manager", "Helm namespace")
    equal(secret["metadata"]["namespace"], "cert-manager", "ExternalSecret namespace")
    for kind in ("Issuer", "ClusterIssuer"):
        issuer = kube[kind.lower() + ".yaml"]
        equal(issuer["kind"], kind, "issuer kind")
        solver, = issuer["spec"]["acme"]["solvers"]
        webhook = solver["dns01"]["webhook"]
        equal(webhook["solverName"], "netcup", kind)
        equal(webhook["groupName"], chart["groupName"], kind)
        equal(webhook["config"]["secretRef"], spec["target"]["name"], kind)
        equal(webhook["config"]["secretNamespace"], secret["metadata"]["namespace"], kind)
    ref = kube["certificate.yaml"]["spec"]["issuerRef"]
    equal(kube[ref["kind"].lower() + ".yaml"]["metadata"]["name"], ref["name"], "certificate issuer")


def check_txt(tools, output, v):
    record = text(output / "terraform/dns_record.tf")
    require(re.search(r'^\s*type\s*=\s*"TXT"\s*$', record, re.M), "expected TXT record")
    literal, = re.findall(r"^\s*content\s*=\s*(.+)$", record, re.M)
    # Never evaluate arbitrary HCL or load a package as a Terraform module. Only
    # a single JSON string with escaped HCL template markers may enter console.
    require(isinstance(json.loads(literal), str) and not re.search(r"(?<!\$)\$\{|(?<!%)%\{", literal),
            "TXT content must be a quoted string without active HCL interpolation")
    result = tools.run("terraform", "console", "-no-color", stdin=f"base64encode({literal})\n")
    equal(base64.b64decode(json.loads(result), validate=True), v["dns.text_value"].encode(), "TXT bytes")


def check_ubuntu(tools, output, v):
    for version in ("24.04", "26.04"):
        image = output / f"packer/ubuntu-{version}-lts"
        username = v[f"ubuntu_{version.replace('.', '_')}_lts.admin_username"]
        config = text(image / "config.pkr.hcl")
        block, = re.findall(r'variable "ssh_username"\s*\{([^}]+)\}', config)
        default, = re.findall(r"default\s*=\s*(.+)", block)
        equal(json.loads(default), username, f"{version} Packer username")
        main = text(image / "main.pkr.hcl")
        template, = re.findall(r'"user-data"\s*=\s*templatefile\("\$\{path.root\}/http/user-data.pkrtpl",\s*\{([^}]+)\}', main)
        for scope in (template, main.replace(template, "")):
            require(re.search(r"^\s*ssh_username\s*=\s*var\.ssh_username\s*$", scope, re.M),
                    f"{version}: SSH and cloud-init must share var.ssh_username")
        user_data = text(image / "http/user-data.pkrtpl")
        marker = "${jsonencode(ssh_username)}"
        require(marker in user_data, f"{version}: cloud-init username must be JSON quoted")
        cloud, = tools.yaml(user_data.replace(marker, json.dumps(username)))
        equal(cloud["autoinstall"]["user-data"]["users"][0]["name"], username, "cloud-init account")


def check_chart_email(package, values, v):
    chart = values["authentik"] if package == "authentik" else values
    equal("email" in chart, v["email.helm_enabled"], "Helm email independent of Compose")
    if not v["email.helm_enabled"]:
        return
    mail = chart["email"]
    mode = v["email.helm_encryption"]
    equal(mail["port"], v["email.helm_port"], "Helm SMTP port")
    if package == "authentik":
        equal(mail["host"], v["email.helm_host"], "Helm SMTP host")
        equal(mail["use_tls"], mode == "starttls", "Helm SMTP STARTTLS")
    else:
        equal(mail["server"], v["email.helm_host"], "Helm SMTP host")
        equal((mail["useSSL"], mail["useTLS"]), (mode == "tls", mode == "starttls"), "Helm SMTP encryption")


def check_workloads(kube, v):
    for kind, prefix in (("deployment", ""), ("cronjob", ""), ("daemonset", "daemonset_"),
                         ("statefulset", "statefulset_")):
        spec = kube[kind + ".yaml"]["spec"]
        if kind == "cronjob":
            spec = spec["jobTemplate"]["spec"]
        container, = spec["template"]["spec"]["containers"]
        equal("resources" in container, v[f"resources.{prefix}enabled"], f"{kind} resources")
        if "resources" in container:
            equal(container["resources"]["limits"]["cpu"], v[f"resources.{prefix}cpu_limit"], f"{kind} CPU limit")
    backend = kube["ingress.yaml"]["spec"]["rules"][0]["http"]["paths"][0]["backend"]["service"]
    equal((backend["name"], backend["port"]["number"]), (v["ingress.service_name"], v["ingress.service_port"]),
          "Ingress backend independent of Service")
    port, = kube["service.yaml"]["spec"]["ports"]
    equal((port["port"], port["targetPort"]), (v["service.port"], v["service.target_port"]), "Service ports")


def check_http(models, package, port, v):
    name = v["service_name"]
    public = name + "-frontend" if package == "excalidash" else name
    for file, model in models.items():
        swarm = file == "swarm.compose.yaml"
        for key, service in model["services"].items():
            labels = (service["deploy"] if swarm else service)["labels"]
            routed = key == public and v["traefik.enabled"]
            equal(labels["traefik.enable"], str(routed).lower(), f"{key} proxy exposure")
            if not swarm:
                for binding in service.get("ports", []):
                    equal(binding["host_ip"], "127.0.0.1", f"{key} bind address")
            if key != public:
                continue
            if not routed:
                if swarm:
                    publish = package == "pgadmin" and v["network.swarm_publish_http"]
                else:
                    publish = not (package == "ollama" and v["network.external"])
                equal(bool(service.get("ports")), publish, f"{key} direct access")
                continue
            require(not service.get("ports"), f"{key} bypasses Traefik")
            provider = "swarm" if swarm else "docker"
            equal(labels[f"traefik.{provider}.network"], v["traefik.network"], "proxy network")
            equal(labels[f"traefik.http.services.{name}.loadbalancer.server.port"], str(port), "proxy port")
            router = f"traefik.http.routers.{name}."
            equal(labels[router + "tls"], "true", "HTTPS")
            equal(labels[router + "entrypoints"], v["traefik.tls_entrypoint"], "HTTPS entrypoint")
            equal(labels.get(router + "tls.certresolver", ""), v["traefik.tls_certresolver"], "TLS resolver")
            equal(labels.get(router + "middlewares", ""), v["traefik.middlewares"], "middleware chain")
            rule = labels[router + "rule"]
            host = f"Host(`{v['traefik.hostname']}`)"
            if package == "ollama":
                require(rule.startswith(host + " && (") and "Path(`/api/chat`)" in rule
                        and "PathPrefix" not in rule and "/api/pull" not in rule and "/api/delete" not in rule,
                        "Ollama router must restrict model management")
            else:
                equal(rule, host, "HTTPS host")


def check_database(docker, model, package, v):
    service = model["services"][v["service_name"]]
    equal(service["labels"]["traefik.enable"], "false", "no HTTP router")
    equal(bool(service.get("ports")), v["network.publish"], "database publication")
    if v["network.publish"]:
        port, = service["ports"]
        equal((port["host_ip"], str(port["published"])), ("127.0.0.1", str(v[f"network.{package}_port"])),
              "database loopback binding")
    tls = v["tls.enabled"]
    if package == "mongodb":
        require("--auth" in service["command"], "MongoDB access control")
        equal("requireTLS" in service["command"], tls, "MongoDB transport")
        equal("--tls" in service["healthcheck"]["test"], tls, "MongoDB probe transport")
        equal(service["environment"]["MONGO_INITDB_DATABASE"], v["database.name"], "application database")
        return
    config = dict(line.split(maxsplit=1) for line in text(docker / f"{package}.conf").splitlines()
                  if line.strip() and not line.lstrip().startswith("#"))
    mounts = {s["source"] for s in service["secrets"]}
    equal(config["aclfile"], "/run/secrets/users.acl", "ACL path")
    equal(mounts, {"users.acl"} | ({"server.crt", "server.key", "ca.crt"} if tls else set()), "cache secrets")
    equal(config["port"], "0" if tls else "6379", "plaintext listener")
    if tls:
        equal(config["tls-port"], "6379", "TLS listener")
        equal(config["tls-auth-clients"], "yes" if v["tls.require_client_cert"] else "no", "client certificates")
    mode = v["persistence.mode"]
    equal(config["appendonly"], "yes" if mode in ("aof", "both") else "no", "append-only log")
    equal(config["save"], f"{v['persistence.snapshot_interval']} 1" if mode in ("rdb", "both") else '""', "snapshot")
    equal("/data" in service.get("tmpfs", []), mode == "none", "ephemeral cache")
    equal(config.get("maxmemory-policy"), v["memory.policy"] if v["memory.max_mb"] else None, "eviction")


def check_excalidash(models, kube, v):
    name = v["service_name"]
    backend = name + "-backend"
    oidc = v["auth.oidc_enabled"]
    mode = ("oidc_enforced" if v["auth.oidc_enforced"] else "hybrid") if oidc else "local"
    config = kube["ConfigMap", backend]["data"]
    for env in [config, *(m["services"][backend]["environment"] for m in models.values())]:
        equal(env["AUTH_MODE"], mode, "ExcaliDash sign-in")
        equal("OIDC_REDIRECT_URI" in env, oidc, "OIDC callback")
        if oidc:
            route = "ingress" if env is config else "traefik"
            origin = "https://" + v[f"{route}.hostname"] if v[f"{route}.enabled"] else v["public_url"]
            equal(env["OIDC_REDIRECT_URI"], origin + "/api/auth/oidc/callback", "OIDC redirect origin")
            equal(env["OIDC_FIRST_USER_ADMIN"], "false", "no implicit first admin")
    deployment = kube["Deployment", backend]["spec"]
    equal((deployment["replicas"], deployment["strategy"]["type"]), (1, "Recreate"), "SQLite single writer")
    pod = deployment["template"]["spec"]
    expected = {"JWT_SECRET", "CSRF_SECRET", "API_KEY_HASH_PEPPER"} | ({"OIDC_CLIENT_SECRET"} if oidc else set())
    refs = {e["name"]: e["valueFrom"]["secretKeyRef"] for e in pod["containers"][0]["env"]}
    equal(refs, {key: {"name": v["access.secret_name"], "key": key} for key in expected}, "backend secrets")
    require(not expected.intersection(config), "secrets in ConfigMap")
    equal(("Ingress", name) in kube, v["ingress.enabled"], "Ingress selection")
    if v["ingress.enabled"]:
        spec = kube["Ingress", name]["spec"]
        equal(bool(spec.get("tls")), oidc or v["ingress.tls_enabled"], "OIDC requires HTTPS")
        target = spec["rules"][0]["http"]["paths"][0]["backend"]["service"]
        equal(target["name"], name + "-frontend", "Ingress must not expose the backend")


def check_litellm(tools, docker, model, v):
    config, = tools.yaml(text(docker / "config.yaml"))
    env = model["services"][v["service_name"]]["environment"]
    settings = config["general_settings"]
    equal(settings["master_key"], "os.environ/LITELLM_MASTER_KEY", "gateway key source")
    db = v["database.mode"] != "none"
    equal(env.get("DISABLE_ADMIN_UI") == "true", not db, "database-free UI")
    equal("UI_PASSWORD" in env, db and v["auth.bootstrap_enabled"], "bootstrap credentials")
    equal("GENERIC_CLIENT_SECRET" in env, db and v["traefik.enabled"] and v["auth.oidc_enabled"], "OIDC")
    aliases = {}
    for provider in ("ollama", "openai"):
        if v["provider"] in (provider, "both"):
            for kind in ("chat", "embedding"):
                if v[f"{provider}.{kind}_model"]:
                    aliases[v[f"{provider}.{kind}_alias"]] = v[f"{provider}.api_base"]
    routes = {route["model_name"]: route["litellm_params"]["api_base"] for route in config["model_list"]}
    equal(routes, aliases, "private vs hosted model destinations")


def downstream(tools, output, package, v):
    docker = output / "docker"
    models = {path.name: compose(tools, path, package, v)
              for path in sorted(docker.glob("*.y*ml")) if path.stem.split(".")[-1] == "compose"}
    helm = {path.name: tools.helm(path)
            for path in sorted((output / "helm-release").glob("*.y*ml"))
            if path.stem.split(".")[-1] == "values"}
    kube = {}
    for path in sorted((output / "kubernetes").rglob("*.y*ml")):
        for obj in tools.yaml(text(path)):
            require(obj["apiVersion"] and obj["kind"] and obj["metadata"]["name"], f"{path}: missing identity")
            key = (obj["kind"], obj["metadata"]["name"]) if package == "excalidash" else path.name
            kube[key] = obj
    if (output / "terraform").is_dir():
        tools.run("terraform", "fmt", "-write=false", "-recursive", output / "terraform")
    for image in sorted((output / "packer").glob("*")):
        if image.is_dir():
            tools.run("packer", "validate", "-syntax-only", image)
            for asset in re.findall(r'"(?:\$\{path.root\}/)?((?:files|http)/[^"$]+)"', text(image / "main.pkr.hcl")):
                require(".." not in Path(asset).parts and (image / asset).is_file(), f"{image}: missing {asset}")
    if package in ("authentik", "netbox"):
        check_chart_email(package, helm["values.yaml"], v)
    http_ports = {"excalidash": 8080, "pgadmin": 5050, "ollama": 11434, "litellm": 4000, "mem0": 8000}
    if package in http_ports:
        check_http(models, package, http_ports[package], v)
    if package == "kubernetes":
        check_workloads(kube, v)
    elif package == "excalidash":
        check_excalidash(models, kube, v)
    elif package in ("mongodb", "redis", "valkey"):
        check_database(docker, models["compose.yaml"], package, v)
    elif package == "pgadmin":
        compile(text(docker / "config_local.py"), "config_local.py", "exec")
        servers = json.loads(text(docker / "servers.json"))["Servers"]
        equal(bool(servers), v["server.enabled"], "pgAdmin connection import")
        if servers:
            server = servers["1"]
            equal((server["Name"], server["Host"], server["Port"]),
                  (v["server.name"], v["server.host"], v["server.port"]), "pgAdmin connection")
            params = server["ConnectionParameters"]
            equal(params["sslmode"], v["server.sslmode"], "PostgreSQL TLS")
            equal("sslrootcert" in params, v["server.sslmode"] == "verify-full", "trusted CA")
    elif package == "litellm":
        check_litellm(tools, docker, models["compose.yaml"], v)
    elif package == "mem0":
        compile(text(docker / "serve.py"), "serve.py", "exec")
        name = v["service_name"]
        services = models["compose.yaml"]["services"]
        env = services[name]["environment"]
        equal(env["AUTH_DISABLED"], "false", "Mem0 authentication")
        equal(env["OPENAI_BASE_URL"], v["models.base_url"], "Mem0 model endpoint")
        equal(name + "-db" in services, not v["database.external"], "bundled pgvector")
        equal(name + "-dashboard" in services, v["dashboard.enabled"], "dashboard selection")
        if v["dashboard.enabled"]:
            api = "https://" + v["traefik.hostname"] if v["traefik.enabled"] else f"http://127.0.0.1:{v['network.http_port']}"
            equal(services[name + "-dashboard"]["environment"]["NEXT_PUBLIC_API_URL"], api, "browser API")
    elif package == "ollama":
        service = models["compose.yaml"]["services"][v["service_name"]]
        equal(service["environment"]["OLLAMA_KEEP_ALIVE"], str(v["inference.keep_alive"]), "model retention")
        if v["gpu.backend"] == "nvidia":
            device, = service["deploy"]["resources"]["reservations"]["devices"]
            equal(device.get("device_ids", []), [v["gpu.device_id"]] if v["gpu.device_id"] else [], "GPU selection")
    elif package == "n8n":
        check_n8n(models["compose.yaml"], models["swarm.compose.yaml"], v)
    elif package == "arcane" and v["auth.oidc_enabled"]:
        manager = models["compose.yaml"]["services"]["arcane"]
        agent = models["agent.compose.yaml"]["services"]["arcane-agent"]
        env = manager["environment"]
        equal(env["OIDC_ISSUER_URL"], v["auth.oidc_issuer_url"], "OIDC issuer")
        equal((env["PUID"], env["PGID"]), (str(v["security.uid"]), str(v["security.gid"])), "manager IDs")
        for service, key in ((manager, "storage.data_path"), (agent, "storage.agent_data_volume")):
            data, = [mount for mount in service["volumes"] if mount["target"] == "/app/data"]
            equal(data["source"], v[key], key)
    elif package in ("authentik", "netbox", "gitlab") and v["email.enabled"]:
        implicit = v["email.encryption"] == "tls"
        starttls = v["email.encryption"] == "starttls"
        if package == "gitlab":
            config = text(docker / "config/gitlab.rb")
            for field, enabled in (("smtp_ssl", implicit), ("smtp_enable_starttls_auto", starttls)):
                require(re.search(rf"gitlab_rails\['{field}'\]\s*= {str(enabled).lower()}$", config, re.M), field)
        else:
            prefix = "AUTHENTIK_EMAIL__" if package == "authentik" else "EMAIL_"
            services = models["compose.yaml"]["services"]
            senders = [s["environment"] for s in services.values() if prefix + "PORT" in s.get("environment", {})]
            equal(len(senders), 2, "SMTP on server and worker")
            for env in senders:
                equal(env.get(prefix + "USE_SSL") == "True", implicit, "SMTP implicit TLS")
                equal(env.get(prefix + "USE_TLS") == "True", starttls, "SMTP STARTTLS")
    elif package == "postgres":
        check_postgres(models["compose.yaml"], models["swarm.compose.yaml"], v)
    elif package == "uptimekuma":
        model = models["compose.yaml"]
        volume = v["storage.data_volume"] or "uptimekuma-data"
        equal(set(model["volumes"]), {volume}, "Uptime Kuma data volume")
        data, = model["services"][v["service_name"]]["volumes"]
        equal((data["source"], data["target"]), (volume, "/app/data"), "Uptime Kuma data mount")
    elif package == "bind9":
        check_bind(tools, docker, models["compose.yaml"], v)
    elif package == "cert-manager":
        equal(kube["certificate.yaml"]["spec"]["dnsNames"],
              [name.strip() for name in v["certificate.dns_names"].split(",")], "certificate DNS names")
        if v["acme.solver_type"] == "netcup-dns01":
            check_netcup(kube, helm, v)
    elif package == "traefik":
        auth = kube["forwardauth-middleware.yaml"]["spec"]["forwardAuth"]
        for key, field in (("middleware.auth_response_headers", "authResponseHeaders"),
                           ("middleware.auth_request_headers", "authRequestHeaders")):
            if v[key + "_enabled"]:
                equal(auth[field], [header.strip() for header in v[key]], field)
            else:
                require(field not in auth, f"unexpected {field}")
        allow = kube["ipallowlist.yaml"]["spec"]["ipAllowList"]
        equal(allow["sourceRange"], [cidr.strip() for cidr in v["middleware.source_ranges"]], "source ranges")
        if v["middleware.excluded_ips_enabled"]:
            equal(allow["ipStrategy"]["excludedIPs"],
                  [cidr.strip() for cidr in v["middleware.excluded_ips"]], "excluded IPs")
    elif package == "cloudflare":
        require("compose.yaml" in models, "missing Cloudflare tunnel deployment")
        if v["dns.record_type"] == "TXT":
            check_txt(tools, output, v)
    elif package == "mysql":
        secret = models["compose.yaml"]["secrets"]["mysql_root_password"]
        equal(secret["file"], tools.docker["MYSQL_ROOT_PASSWORD_PATH"], "MySQL root password file")
    elif package == "proxmox":
        check_ubuntu(tools, output, v)
    elif package == "nextcloud":
        prefix = v["database.type"].upper()
        database = "MYSQL_DATABASE" if prefix == "MYSQL" else "POSTGRES_DB"
        for name in ("compose.yaml", "swarm.compose.yaml"):
            services = models[name]["services"]
            app = services["nextcloud-app"]["environment"]
            equal(app["NEXTCLOUD_ADMIN_USER"], v["admin_user"], f"{name} admin fallback")
            equal(app["REDIS_HOST"], "nextcloud-redis", "Redis service")
            db = services["nextcloud-db"]["environment"]
            for role in ("app", "cron"):
                env = services[f"nextcloud-{role}"]["environment"]
                equal(env[f"{prefix}_HOST"], "nextcloud-db", role)
                for key in (database, f"{prefix}_USER", f"{prefix}_PASSWORD"):
                    equal(env[key], db[key], f"{role} {key}")
    elif package == "netbird":
        services = models["compose.yaml"]["services"]
        server = services["netbird-server"]
        config, = tools.yaml(text(docker / "config/config.yaml"))
        mount, = [m for m in server["volumes"] if m["target"] == "/etc/netbird/config.yaml"]
        equal((mount["source"], mount["read_only"]), (tools.docker["NETBIRD_CONFIG_FILE"], True), "NetBird config")
        equal(server["command"], ["--config", mount["target"]], "NetBird server command")
        dashboard = services["dashboard"]["environment"]
        equal(config["server"]["auth"]["issuer"], dashboard["AUTH_AUTHORITY"], "NetBird issuer")
        equal(dashboard["NETBIRD_MGMT_API_ENDPOINT"], f"http://{v['public_hostname']}", "NetBird endpoint")


def select_packages(selectors, packages):
    if not selectors:
        return packages
    selected = set()
    for selector in selectors:
        path = Path(os.path.abspath(selector))
        matches = [p for p in packages if selector == p.name or path == p or p in path.parents]
        require(len(matches) == 1, f"unknown or ambiguous package path/slug: {selector}")
        selected.add(matches[0])
    return sorted(selected)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cli", default="boilerplates", help="standalone Go CLI executable")
    parser.add_argument("packages", nargs="*", help="service directory, changed path or slug (default: all)")
    args = parser.parse_args()
    cli = shutil.which(args.cli)
    require(cli, f"cannot find executable {args.cli}; pass --cli /path/to/boilerplates")
    cli = Path(cli).absolute()
    scratch_parent = Path(tempfile.gettempdir()).resolve()
    require(ROOT not in (scratch_parent, *scratch_parent.parents), "set TMPDIR outside the checkout")
    with tempfile.TemporaryDirectory(dir=scratch_parent) as tmp:
        tools = Tools(Path(tmp))
        packages = sorted(PACKAGES.iterdir())
        # The layout check runs validate --json --strict once, in sorted package order.
        results = json.loads(tools.run(sys.executable, "-I", "-B", TESTS / "check_manifests.py",
                                       "--cli", cli, "--json"))
        require(isinstance(results, list) and len(results) == len(packages),
                "expected one CLI validation result per package")
        templates = dict(zip(packages, results))
        print(tools.run(sys.executable, "-I", "-B", TESTS / "check_helm_metadata.py"), end="")
        selected = select_packages(args.packages, packages)
        variants = json.loads(text(TESTS / "deployment_variants.json"))
        stale = variants.keys() - {p.name for p in packages}
        require(not stale, f"fixtures reference missing packages: {stale}")
        count = 0
        for package in selected:
            template = templates[package]
            expected = {Path(path) for path in template["files"]}
            items = [item for group in template["variables"] for item in group["items"]]
            # Only literal defaults are known before rendering. Leave expressions to the CLI.
            defaults = {item["name"]: item["default"] for item in items if "default" in item}
            ordinary = basic_inputs(items)
            for name, overrides in {"basic": {}, **variants.get(package.name, {})}.items():
                print(f"Checking {package.name}/{name}", flush=True)
                inputs = {**ordinary, **overrides}
                output = tools.scratch / f"render-{count}"
                render(tools, cli, package, output, inputs, expected)
                downstream(tools, output, package.name, {**defaults, **inputs})
                count += 1
        print(f"Checked {len(selected)} packages ({count} renders) offline")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, TypeError, IndexError, OSError, subprocess.TimeoutExpired) as error:
        raise SystemExit(f"Deployment check failed: {error}") from error
