# cf-discover

A static source-code scanner that infers what services a project would expose
and writes a draft config for `cft` or `cf-bridge` to consume.

Where `cft` and `cf-bridge` know about tunnels and `infra/.env` files,
`cf-discover` (the `cfd` CLI) reads the *application source itself*. It
recognises:

- **Spring Boot** — `pom.xml` / `build.gradle` + `application*.{yml,properties}` (reads `server.port`)
- **Go** — `go.mod` + `*.go` (matches `http.ListenAndServe(":N", ...)`, `gin.Run(":N")`, `echo.Start(":N")`, etc.)
- **React / Vite / Next / CRA** — `package.json` + `vite.config.*` / `.env` / dev scripts
- **React Native** — `package.json` with `react-native` (flagged as mobile, not tunnelled)
- **docker-compose** — `docker-compose.yml` / `compose.yml`, handling `${VAR:-default}` interpolation
- **Kubernetes** — `Service.spec.ports` and `Ingress.spec.rules[].host`, with backend-name → app-service inheritance

It does *not* run your build, your package manager, or your compiler. It just
parses files.

## Install

```bash
cd cf-discover
sudo ./install.sh         # → /usr/local/bin/cfd
cfd doctor
```

Requires Python 3.8+ and PyYAML.

## Commands

### `cfd scan PATH`

Inspect a single source tree (root of a repo or a sub-project).

```bash
cfd scan ~/code/my-app
cfd scan . --json
```

Reports each service it finds with its kind, ports, hostnames, and per-finding
confidence (`high` / `medium` / `low`). Confidence comes from the source: an
explicit `server.port: 8080` in `application.yml` is `high`; the Spring Boot
default of 8080 is `low`.

### `cfd scan-many ROOT`

Iterate over every immediate subdirectory of `ROOT` and report each. Useful
for a workspace folder with one project per child.

```bash
cfd scan-many ~/code
cfd scan-many ~/products --json
```

### `cfd emit PATH --format {yaml,sh,env}`

Write a config in one of three formats. Always reviewable, never executed
directly.

| Format | Output | Consumer |
|---|---|---|
| `yaml` | A structured `cft.yaml` spec — services, ports, hostnames, confidence | Human review or downstream tooling |
| `sh` | A shell script of `cft add <name> --route HOST=URL` commands | Run by hand after review |
| `env` | An `infra/.env` with `FRONTEND_PORT`, `BACKEND_PORT`, `APP_HOSTNAME`, `API_HOSTNAME` | Drop into a product folder for `cf-bridge` to pick up |

```bash
cfd emit ~/code/my-app --format env -o ~/products/my-app/infra/.env
cfd emit ~/code/my-app --format sh > register.sh
cfd emit ~/code/my-app --format yaml > my-app.cft.yaml
```

### `cfd doctor`

Print Python + PyYAML versions and list the detectors that are active.

## What it finds — by language

### Spring Boot

Looks for `pom.xml` or `build.gradle*` containing `spring-boot`. Reads every
`application*.{yml,yaml,properties}` under the project root, extracting
`server.port`. If no explicit port is set, falls back to Spring's default
(8080, marked `low` confidence).

The artifact is reported as a `spring` kind, named "backend" (or the sub-dir
name in a monorepo).

### Go

Looks for `go.mod`, then greps every `.go` file for:

- `http.ListenAndServe(":8080", ...)`
- `net.Listen("tcp", ":8080")`
- `r.Run(":8080")` (gin)
- `echo.Start(":8080")`
- `.Start(":8080")` (any framework)

Lower-confidence: bare assignments like `addr := ":8080"` are picked up if no
Listen-call is found.

### React / Vite / Next / CRA

Reads `package.json` and looks for `react`, `react-dom`, `vite`, `next`, or
`react-scripts`. Port detection order:

1. `vite.config.{js,ts,mjs,cjs}` → `server.port` (`high`)
2. `.env*` files → `PORT` or `VITE_PORT` (`high`)
3. `package.json` `scripts.<name>` containing `--port N` (`medium`)
4. Framework default (5173 for Vite, 3000 for CRA/Next) (`low`)

### React Native

Detected by `react-native` in dependencies or `metro.config.js`. Metro's
dev port (8081) is reported with a clear note that this is a mobile app and
shouldn't be tunnelled.

### docker-compose

Parses `docker-compose.yml` / `compose.yml`. For each service, extracts the
*host* side of every port mapping:

| Form | Extracted |
|---|---|
| `"8080:80"` | 8080 |
| `"127.0.0.1:8080:80"` | 8080 |
| `"${FRONTEND_PORT:-8080}:80"` | 8080 (the default) |
| `"127.0.0.1:${FRONTEND_PORT:-8080}:80"` | 8080 |
| `"${FRONTEND_PORT}:80"` | not detected (no default — caller should set the env var) |

Services without published ports are flagged as internal-only and not
recommended for tunnelling.

### Kubernetes

Walks `k8s/`, `kubernetes/`, `deploy/`, `manifests/`, or `kustomize/`
directories (plus any `*.yaml` with `apiVersion` at the project root).

- **Service** objects → `spec.ports[].port` / `nodePort`
- **Ingress** objects → `spec.rules[].host`, *with* the backend service name
  extracted so that Ingress hostnames can be inherited by matching Spring /
  Go / React services (e.g. an Ingress routing `api.example.com → my-backend`
  will copy `api.example.com` onto a Spring service named `my-backend`).

K8s hostnames come with a note that production K8s usually goes through an
ingress controller, not cloudflared directly — but the data is captured for
hybrid setups where you tunnel into a cluster's ingress controller.

## Confidence levels

| Level | Meaning |
|---|---|
| `high` | An explicit declaration (Spring `server.port`, compose ports, env var, Ingress host) |
| `medium` | An inference from a script flag, a K8s Service `port`, or a partial match |
| `low` | A framework default with no override found |

The `--format sh` emitter prefers `high` ports. The `--format env` emitter
takes the first match per service kind — review the output before applying.

## How it composes with cft and cf-bridge

```
            ┌───────────────────────────────────────────────────┐
            │                  your source code                  │
            └─────────────────────────┬─────────────────────────┘
                                      │
                                      │ cfd scan / cfd emit
                                      ▼
                          ┌───────────────────────┐
                          │ infra/.env (per-product) │
                          └───────────────┬───────┘
                                          │
                                          │ cfb plan / cfb apply
                                          ▼
                          ┌───────────────────────┐
                          │   ~/.cloudflared/      │
                          │      config.yml        │
                          │ (one shared tunnel)    │
                          └───────────────┬───────┘
                                          │
                                          │ cft add / cft sync
                                          ▼
                                  Cloudflare DNS
                                  cloudflared HUP
```

A typical onboarding for a new product:

```bash
# 1. Discover what the source declares
cfd scan ~/code/new-project

# 2. Write a draft infra/.env you can review and commit
cfd emit ~/code/new-project --format env -o ~/products/new-project/infra/.env

# 3. Edit the .env if you need to (e.g. set hostnames cfd couldn't find)

# 4. Plan against everything else already in the tunnel + against Cloudflare DNS
cfb plan --products ~/products

# 5. Apply if clean
cfb apply --products ~/products
```

## Limitations

- Static analysis only — if your port comes from a runtime env var with no
  default in source, `cfd` can't see it. The output will note that.
- Custom HTTP frameworks not in the regex list won't have their port detected.
  Add a Listen-style call in a new language? PRs welcome.
- Hostname extraction from app source code (e.g. an Ingress in your `helm/`
  templates with templated values) is best-effort — Helm/Kustomize aren't
  rendered.
- `cfd` never queries the network. Cloudflare API calls happen in `cfb`/`cft`
  only.

## Exit codes

- `0` — success
- `1` — error (bad path, missing PyYAML, etc.)
- `130` — interrupted
