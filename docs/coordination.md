# Cloudflare tooling — how the three tools fit together

You have three small CLIs that together let you run many self-hosted products
behind one Cloudflare Tunnel. Each is independently installable; together
they form a tidy pipeline from source code to live HTTPS.

## At a glance

| Tool | What it owns | Talks to |
|---|---|---|
| **`cft`** | A single cloudflared tunnel: its `~/.cloudflared/config.yml`, the named ingress blocks inside it, and the matching Cloudflare DNS records | cloudflared (SIGHUP), Cloudflare DNS API |
| **`cfb`** (cf-bridge) | A *set* of products that share one tunnel. Pre-flight checks: port conflicts on the host, hostname conflicts across products, existing DNS records | Reads `infra/.env` per product, reads `cft`'s config and Cloudflare DNS, then **calls `cft add`** for cleared products |
| **`cfd`** (cf-discover) | Static analysis of application source — Spring, Go, React/Vite/Next/CRA, React Native, docker-compose, Kubernetes. Emits an `infra/.env`, a `cft add` shell script, or a YAML spec | Reads source files only. Never opens a network connection. |

The dependency direction is one-way: `cfd` produces input for `cfb` and
`cft`; `cfb` orchestrates `cft`; `cft` is the only writer that touches
config and DNS.

```
                                source code
                                     │
                                     │ cfd scan / cfd emit
                                     ▼
                          ┌──────────────────────┐
                          │  product/infra/.env  │  ← one per product
                          └────────────┬─────────┘
                                       │
                                       │ cfb plan  → conflict report
                                       │ cfb apply → cleared products
                                       ▼
                          ┌──────────────────────┐
                          │ ~/.cloudflared/      │
                          │    config.yml        │  ← single shared file
                          │ (cft owns this)      │
                          └────────────┬─────────┘
                                       │
                                       │ cft sync  → reconciles…
                                       ▼
                           Cloudflare DNS + cloudflared
```

## Recommended directory layout

The simplest layout that scales:

```
~/cf-tools/                       (the three tools, side by side)
├── cf-tunnel/                    cft binary + install.sh + README
├── cf-bridge/                    cfb binary + install.sh + README
└── cf-discover/                  cfd binary + install.sh + README

~/products/                       (one folder per live product on this host)
├── web-builder/
│   ├── infra/
│   │   ├── .env                  ← cfb reads this
│   │   ├── docker-compose.yml
│   │   └── scripts/run.sh        (product-specific bring-up)
│   └── src/ ...
├── docs-site/
│   └── infra/.env
└── status-page/
    └── infra/.env

~/code/                           (source repos you might *adopt* as products)
├── new-rn-app/                   not yet a product; cfd can preview it
├── prototype-go-service/
└── ...
```

Each *product* folder is something this host is actively serving. Each *code*
folder may or may not become a product later. `cfd` is the on-ramp from
`~/code/x` to `~/products/x`.

## End-to-end workflow

### 1. One-time host setup

```bash
cd ~/cf-tools/cf-tunnel  && sudo ./install.sh && cft init
cd ~/cf-tools/cf-bridge  && sudo ./install.sh
cd ~/cf-tools/cf-discover && sudo ./install.sh
cfb doctor                       # verifies the whole chain
```

`cft init` is interactive — it installs `cloudflared`, creates a tunnel,
writes `~/.cloudflared/config.yml` with a catch-all rule, asks for a
Cloudflare API token, and installs the systemd service. Everything else
builds on this.

### 2. Adopting a new product from source

```bash
# Show what the source declares (read-only, no changes)
cfd scan ~/code/new-rn-app

# If it looks right, draft an .env and put it in the products tree
mkdir -p ~/products/new-rn-app/infra
cfd emit ~/code/new-rn-app --format env -o ~/products/new-rn-app/infra/.env

# Open the .env and set anything cfd couldn't infer (typically hostnames)
$EDITOR ~/products/new-rn-app/infra/.env

# Pre-flight against everything else on this host + against Cloudflare DNS
cfb plan --products ~/products

# If "All products clear", go live
cfb apply --products ~/products
```

`cfb apply` only registers products that cleared every check. Anything with
a port conflict, hostname collision, or pre-existing DNS pointing elsewhere
is skipped and reported.

### 3. Day-to-day operations

```bash
cfb status                       # quick health: tunnel + registered products
cft list                         # what's in the config
cft sync --dry-run               # preview pending DNS changes (no writes)
cfb remove old-prototype         # unregister a product (passes through to cft)
```

Anything you do by hand to `~/.cloudflared/config.yml` is fine: `cft sync`
reconciles whatever's in the file. Marker blocks (`# >>> name >>>` / `# <<<
name <<<`) are how `cft remove` finds entries; hand-added entries become
"orphans" that `cft list` shows but won't be touched by `cft remove`.

### 4. CI / automation

`cfb plan --json` emits a machine-readable report and exits with code 2 when
conflicts exist. Wire it into a deploy gate:

```bash
if ! cfb plan --json > /tmp/plan.json; then
    jq '.products[] | select(.clean == false) | .name' /tmp/plan.json
    exit 1
fi
cfb apply -y
```

## Boundaries — who owns what

A clear rule of thumb that prevents stepping on each other's toes:

| File / resource | Owner | Read by |
|---|---|---|
| `~/.cloudflared/config.yml` | **`cft`** only writes; `cfb` reads it | `cfb`, you (via `cft show` / `cft edit`) |
| `~/.cloudflared/.env` (API token) | You (set during `cft init`); `cft`, `cfb` read | `cft`, `cfb` |
| Cloudflare DNS records | **`cft`** only writes (proxied CNAMEs to its tunnel); `cfb` reads | `cfb` (read-only pre-flight) |
| `<products>/<name>/infra/.env` | You write; `cfd` can draft | `cfb` reads to discover ports + hostnames |
| Application source code | You write; `cfd` reads | `cfd` only |
| Cloudflare account zones | You | `cft sync` discovers them via API |

`cfb` and `cfd` never call `~/.cloudflared/` write APIs directly. They
emit instructions that `cft` then runs. This keeps the failure modes
small: if `cft sync` ever does something wrong, you know exactly which
process touched DNS.

## Anti-patterns to avoid

- **Don't have multiple `cft` instances managing the same `config.yml`.**
  One config, one cloudflared, one tunnel per host.
- **Don't hand-edit a `# >>> name >>>` block.** Use `cft add` to rewrite it
  (it's idempotent and atomic). Hand edits outside a marker block are fine
  and become orphans.
- **Don't run `cfd emit ... -o` over an existing `infra/.env` without
  reviewing.** `cfd` is a scaffolder, not a merger. Diff its output against
  your current `.env` before overwriting.
- **Don't put the same hostname in two products.** `cfb plan` catches this,
  but if you bypass `cfb` and use `cft add` directly, you can wedge yourself.
- **Don't use `cfd` against build artifacts.** It walks source trees and
  ignores `node_modules`, `target`, `build`, `dist`, but if you point it
  at, say, a `dist/` directory, you'll get nothing useful.

## When each tool is overkill

- One product, one host, no DNS to set up: skip `cfb` and `cfd` and just use
  `cft add` directly. The whole `cft` workflow is two commands (`cft init`
  then `cft add my-thing --route ...`).
- Two or three products, no monorepos, no Spring/Go scan needed: skip `cfd`,
  hand-write each `infra/.env`, run `cfb plan` + `cfb apply`.
- New language stack, complex source-code layout, or many subprojects:
  start with `cfd` to draft the `.env`s, then `cfb`, then let `cft` finish.

## Versioning

Each tool ships its own version. They don't have to upgrade in lockstep —
the interfaces between them are just files and shell commands:

- `cfd → infra/.env`: the env-var names (`FRONTEND_PORT`, `APP_HOSTNAME`,
  …) are the contract.
- `cfb → cft`: `cfb` shells out to `cft add NAME --route HOST=URL` and
  `cft remove NAME`. As long as those flags stay stable, either tool can
  evolve independently.

If you only care about one tool's behaviour at a time, the others are
black boxes. That's the point.
