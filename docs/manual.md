# cf-stack manual

A reference for day-to-day use. For architecture and design rationale see
`docs/coordination.md`. For each individual tool's full surface see
`tools/cf-*/README.md`.

---

## Table of contents

1. [The mental model](#1-the-mental-model)
2. [Daily commands](#2-daily-commands)
3. [The scan → review → apply workflow](#3-the-scan--review--apply-workflow)
4. [Reading a plan report](#4-reading-a-plan-report)
5. [Editing `infra/.env` by hand](#5-editing-infraenv-by-hand)
6. [Backing out — undo at every stage](#6-backing-out--undo-at-every-stage)
7. [Power-user passthrough](#7-power-user-passthrough)
8. [Troubleshooting](#8-troubleshooting)
9. [Configuration reference](#9-configuration-reference)
10. [Command quick reference](#10-command-quick-reference)

---

## 1. The mental model

Four binaries on your PATH after installation, in three layers:

```
        cf            ← UX surface; you mostly use this
        │
        ├─→ cfd      ← reads source code, never touches anything else
        ├─→ cfb      ← reads .env files + Cloudflare, calls cft to write
        └─→ cft      ← the only thing that writes config or DNS
```

The safety rule that follows: anything labelled **scan**, **plan**, **check**,
**list**, **show**, **status**, **doctor**, or **dry-run** is read-only. The
operations that write are **apply**, **publish**, **add**, **remove**, and
**sync**. If your command name doesn't contain one of those write verbs, it
cannot break anything.

Three places state lives:

| Location | Owned by | What's in it |
|---|---|---|
| `~/.cloudflared/config.yml` | `cft` | Ingress rules — which hostname routes to which localhost port |
| `~/.cloudflared/.env` | you | Cloudflare API token (chmod 600) |
| `~/products/<name>/infra/.env` | you (cfd drafts) | Ports and hostnames for one product |
| Cloudflare DNS | `cft` (proxied CNAMEs only) | Public DNS records for your domains |

`cf` itself stores nothing except the workspace paths at `~/.config/cf/config`.

---

## 2. Daily commands

Every verb below is a `cf <verb>`. Run any one with `--help` for its flags.

| Verb | What it does | Writes? |
|---|---|---|
| `cf` | Interactive menu of all the tasks below | depends on what you pick |
| `cf setup` | First-time host setup — runs `cft init` and saves workspace paths | yes (creates ~/.cloudflared and workspace dirs) |
| `cf adopt [SRC]` | Walk a source repo through scan → draft .env → review → plan → apply | yes at step 5 (with confirmation) |
| `cf list` | Tunnel status + every product in your workspace, with state | no |
| `cf check` | Dry-run: report port + hostname + DNS conflicts across all products | no |
| `cf publish` | Apply: register every cleared product with the tunnel | yes |
| `cf publish --only NAME` | Same, but just that one product | yes |
| `cf publish -y` | Skip the confirmation prompt | yes |
| `cf remove [NAME]` | Unregister a product (interactive picker if NAME omitted) | yes |
| `cf doctor` | Verify all three tools + token are healthy | no |

The interactive menu shows you the same seven verbs as a numbered list. Use
it when you're not sure where to start.

---

## 3. The scan → review → apply workflow

This is the workflow you asked about specifically: a source repo lands on
your host, you want to look at what it would publish, decide whether to do
it, then do it. There are two ways to do this — guided and manual. Both
walk through the same steps; the guided one is fewer keystrokes.

### Guided — `cf adopt` does it all

```bash
cf adopt ~/code/new-service
```

Five steps, with you confirming at each interesting one:

1. **Scan.** Runs `cfd scan` on the source. Prints what it found — services,
   ports, hostnames, with a confidence label per finding. You see this
   before anything is written.
2. **Name.** Asks what to call this product. Default is the source dir name.
3. **Draft.** Writes `~/products/<name>/infra/.env` with the detected ports
   and hostnames. Refuses to overwrite an existing file unless you say yes.
4. **Review.** Opens that `.env` in `$EDITOR` so you can correct anything
   `cfd` got wrong or fill in hostnames it couldn't infer. Skip the editor
   by answering `n` if the draft looks right.
5. **Plan + apply.** Runs `cfb plan` to surface conflicts. If the plan is
   clean, asks whether to register with the tunnel. If you answer `n`, the
   `.env` is saved but the tunnel isn't touched — you can come back later
   with `cf publish`.

If the plan is *not* clean, `cf adopt` stops and tells you what to fix.
Nothing has been written to the tunnel or to DNS at this point.

### Manual — when you want to inspect first

If you're not sure you want `cf adopt` to draft the file for you, run each
step explicitly:

```bash
# Read-only scan; no files written
cfd scan ~/code/new-service

# Look at three different draft formats without committing to any
cfd emit ~/code/new-service --format yaml         # to stdout
cfd emit ~/code/new-service --format sh           # to stdout
cfd emit ~/code/new-service --format env          # to stdout

# When ready, write the .env into your products tree
mkdir -p ~/products/new-service/infra
cfd emit ~/code/new-service --format env \
    -o ~/products/new-service/infra/.env

# Edit by hand
$EDITOR ~/products/new-service/infra/.env

# Plan against everything else; non-zero exit if conflicts exist
cf check

# Apply if the plan is clean
cf publish --only new-service
```

This is the same as `cf adopt` minus the prompts — useful when you want
finer control or scripting.

### What you see at each step

A typical clean scan against a Spring + React monorepo:

```
Project: my-service
  root: /home/you/code/my-service

  spring         backend
    port 8080   (backend, high, src/main/resources/application.yml:server.port)

  react          frontend
    port 5173   (frontend, low, framework default)

  compose        frontend
    port 8090   (frontend, high, docker-compose.yml:services.frontend.ports)

  compose        backend
    port 8091   (backend, high, docker-compose.yml:services.backend.ports)

  compose        postgres
    port 5432   (db, high, docker-compose.yml:services.postgres.ports)
```

Three things to read from that:

- **Confidence labels** — `high` means the source declared it explicitly.
  `low` means cfd fell back to a framework default (Vite uses 5173 if you
  don't override). If `low` appears on a port you care about, double-check
  before publishing.
- **Spring and Compose may both report a backend port** — that's normal when
  you run Spring directly in dev and through docker-compose in production.
  cfd reports both; you choose which the .env should use.
- **Postgres has port 5432** — published locally but **not** something you'd
  ever tunnel publicly. `cfd emit --format env` includes it as
  `POSTGRES_PORT=5432` for `cf check`'s port-collision detection, but it
  won't become a tunnel route because there's no `DB_HOSTNAME`.

---

## 4. Reading a plan report

`cf check` (alias for `cfb plan`) is the safety check before publishing. It
produces three sections.

### Ports table

```
Ports
  PRODUCT              VAR                PORT    STATUS
  web-builder          FRONTEND_PORT      8080    free
  docs-site            FRONTEND_PORT      8080    CONFLICT — also claimed by: web-builder:FRONTEND_PORT
  status-page          FRONTEND_PORT      9100    bound on host (may be this product running, or something else)
  web-builder          POSTGRES_PORT      5432    free
```

Status values:

- `free` — nothing is listening on that port right now.
- `bound on host` — something is listening. Often it's the product itself
  (because you started it before running `cf check`); occasionally it's
  another process. `cf check` doesn't try to identify which — that's your
  call.
- `CONFLICT — also claimed by: X:VAR` — two products in your workspace are
  trying to bind the same port. Hard fail; one of them must change.

### Hostnames table

```
Hostnames (cloudflared routes)
  PRODUCT              HOSTNAME                                 → TARGET             STATUS
  web-builder          web.500kv.co                             http://localhost:8080  new — will be created
  web-builder          api.web.500kv.co                         http://localhost:8081  live (CNAME to our tunnel)
  docs-site            web.500kv.co                             http://localhost:9000  CONFLICT (hostname also claimed by: web-builder)
  status-page          status.500kv.co                          http://localhost:9100  DNS-COLLISION (A record points to '1.2.3.4')
  other-thing          legacy.500kv.co                          http://localhost:7000  hostname already in config.yml as an orphan
```

Status values:

- `new — will be created` — first time we'd register this. Cloudflare DNS
  will get a fresh CNAME.
- `live (CNAME to our tunnel)` — already registered under this product's
  block. Idempotent re-add; nothing changes.
- `CONFLICT (hostname also claimed by: X)` — two products both want this
  hostname. Hard fail.
- `DNS-COLLISION (... points to '...')` — Cloudflare already has a record
  for this hostname pointing somewhere that isn't our tunnel. We won't
  overwrite it; you must delete or move the existing record manually.
- `hostname already in config.yml as an orphan` — present in cloudflared
  config but outside any cf-managed marker block. Hand-edit
  `~/.cloudflared/config.yml` to remove the orphan first.
- `zone not in CF account` — the parent domain isn't in any Cloudflare
  account your token can see. Either the domain is wrong or the token's
  zone scope is wrong.
- `remote-check skipped` — no `CLOUDFLARE_API_TOKEN` set; we couldn't ask
  Cloudflare. The local checks still ran.

### Per-product summary

```
Per-product summary
✓ web-builder — ready to publish
✗ docs-site — NOT ready
  port:     port 8080 (FRONTEND_PORT) also claimed by: web-builder:FRONTEND_PORT
  host:     hostname web.500kv.co also claimed by: web-builder
✗ status-page — NOT ready
  host:     hostname status.500kv.co: DNS already points to '1.2.3.4' (A) — review before publishing
```

The exit code reflects this:

- `0` — every product is clean. `cf publish` will register them all.
- `2` — at least one product has a conflict. `cf publish` will skip those.
- anything else — an unexpected error; the report itself should explain.

### What `cf publish` actually does

For each product where the per-product summary says ✓, `cf publish` runs:

```
cft add <product-name> --route <host1>=http://localhost:<port1> --route <host2>=...
```

That's it. `cft add` patches `~/.cloudflared/config.yml`, calls Cloudflare
to create/update the proxied CNAME records, and SIGHUPs cloudflared. If you
want to see the exact `cft add` invocations before they run, `cf publish`
prints them and asks for confirmation (unless you used `-y`).

---

## 5. Editing `infra/.env` by hand

The contract `cfb` reads is small — a handful of env-var names. Everything
else in the file is ignored (which is convenient because you usually have
other env vars there for your product's own use).

| Variable | Meaning |
|---|---|
| `FRONTEND_PORT` | Host port the public frontend binds on |
| `BACKEND_PORT` | Host port the public backend binds on |
| `POSTGRES_PORT` (or any `*_PORT`) | Other host ports; reported for collision detection, not tunnelled |
| `APP_HOSTNAME` | Hostname → `http://localhost:$FRONTEND_PORT` |
| `API_HOSTNAME` | Hostname → `http://localhost:$BACKEND_PORT` |
| `FRONTEND_URL=https://host/...` | Falls back to `APP_HOSTNAME` if not set |
| `VITE_API_BASE=https://host/...` | Falls back to `API_HOSTNAME` if not set |
| `<PREFIX>_HOSTNAME` + `<PREFIX>_PORT` | Generic pair — `CFG.SVC_HOSTNAME` + `SVC_PORT` becomes a route |

Three small rules:

1. **Comments start with `#`.** Trailing comments work too:
   `FRONTEND_PORT=8080  # web frontend`.
2. **Quoting is optional but tolerated.** `APP_HOSTNAME=app.example.com`
   and `APP_HOSTNAME="app.example.com"` are equivalent.
3. **Variable substitution does NOT happen.** `FRONTEND_URL=https://${HOST}/`
   is treated as a literal `${HOST}`, not expanded.

A complete example for a Spring + React product:

```env
# Ports the product binds locally — must be unique across the host
FRONTEND_PORT=8080
BACKEND_PORT=8081
POSTGRES_PORT=5432

# Public hostnames — these become the tunnel routes
APP_HOSTNAME=web.500kv.co
API_HOSTNAME=api.web.500kv.co

# Anything else here is ignored by cf-stack but used by your product
POSTGRES_PASSWORD=hunter2
JWT_SECRET=...
```

After editing, re-run `cf check` to see what changed.

---

## 6. Backing out — undo at every stage

| Stage | How to back out |
|---|---|
| `cfd scan` ran | nothing to undo; it doesn't write |
| `cfd emit` to stdout | nothing to undo |
| `cfd emit -o file` wrote a draft | `rm` the file, or just edit it |
| `cf adopt` wrote `infra/.env` but didn't publish | `rm -rf ~/products/<name>` |
| `cf check` reported conflicts | nothing happened; just fix the .env |
| `cf publish` ran successfully | `cf remove <name>` (deletes config block + DNS records) |
| `cft add` ran directly | `cft remove <name>` |
| You hand-edited `config.yml` | `cft sync --dry-run` shows pending changes; `cft sync` applies; `cft edit` reopens |

`cf remove` is the only "uninstall a product from the tunnel" path you
should usually need. It's idempotent — re-running it on something already
removed is fine.

Two things `cf remove` does not touch:

- The product's `infra/.env` file — that stays in `~/products/<name>/`.
- The product's actual processes (docker, systemd, etc.) — that's your
  product's responsibility. If you want it fully gone, also `docker compose
  down` and `rm -rf ~/products/<name>` after `cf remove`.

If you ever want to start completely fresh:

```bash
cf remove <each product>
sudo systemctl stop cloudflared
rm -rf ~/.cloudflared           # tunnel state + credentials + token
rm -rf ~/.config/cf             # workspace path config
# ~/products/ and ~/code/ are yours — leave them or delete them
```

Then `cf setup` rebuilds from scratch.

---

## 7. Power-user passthrough

The lower-level tools are still on PATH and `cf` forwards to them when you
want to drop down a layer:

| Wrapper | Equivalent | When to use |
|---|---|---|
| `cf tunnel <args>` | `cft <args>` | One-off cloudflared ops not covered by `cf` verbs |
| `cf bridge <args>` | `cfb <args>` | When you want the raw bridge output (e.g. `cfb plan --json` for CI) |
| `cf discover <args>` | `cfd <args>` | Same — e.g. `cfd emit --format yaml` |

You can also just call `cft` / `cfb` / `cfd` directly; the wrappers are for
muscle memory.

Useful direct-tool incantations:

```bash
# Show only the resolved config file
cft show

# See what DNS changes would happen, without doing them
cft sync --dry-run

# Force a config reload without touching DNS
cft reload

# Get a machine-readable plan for CI gates
cfb plan --products ~/products --json | jq '.products[] | select(.clean == false)'

# Render an HTML-friendly YAML spec without writing a file
cfd emit ~/code/new-thing --format yaml

# Scan every subdirectory of a parent (e.g. a monorepo workspace)
cfd scan-many ~/code
```

---

## 8. Troubleshooting

### `✗ API token: Cloudflare API (GET /user/tokens/verify): Invalid API Token`

The patched cf-stack handles two token kinds (user-scoped and account-owned)
transparently. If you still see this on the patched build, check:

```bash
# Confirm the file is well-formed (no stray whitespace)
cat -A ~/.cloudflared/.env

# Confirm Cloudflare itself accepts the raw token
TOKEN=$(grep ^CLOUDFLARE_API_TOKEN ~/.cloudflared/.env | cut -d= -f2-)
curl -s -H "Authorization: Bearer $TOKEN" \
  https://api.cloudflare.com/client/v4/user/tokens/verify
```

If the curl returns `Invalid API Token` itself, recreate the token. If the
curl returns `success: true` but `cf doctor` still complains, you're on the
unpatched build — update with `./install.sh` from the latest cf-stack zip.

### Token needs which scopes?

Two zone-level permissions, on the domains you'll tunnel through:

- `Zone — Zone — Read` (for `GET /zones?name=`)
- `Zone — DNS — Edit` (for the CNAME create/update/delete)

Either user-scoped or account-owned tokens work.

### `cf check` reports `remote-check skipped` for every hostname

`CLOUDFLARE_API_TOKEN` is not set, or the file isn't readable. Verify with
`cf doctor` — the cf-bridge section should report `Cloudflare API token:
active`. The local conflict checks (port collisions, hostname collisions
across products, existing entries in `config.yml`) still run; only the
remote DNS check is skipped.

### `cf publish` says `cft add failed for <name>`

The product was cleared by `cf check` but `cft add` itself failed. Common
causes:

- The Cloudflare API token doesn't have access to that domain's zone (you
  scoped it to one zone and this hostname is in another).
- DNS for the hostname was created or modified between `cf check` and `cf
  publish` and now collides.
- cloudflared was stopped (`sudo systemctl status cloudflared`); SIGHUP'ing
  it failed.

Run `cft sync --dry-run` to see what cft thinks the pending state is. Then
fix and `cf publish` again — it's idempotent.

### A hostname is "live (CNAME to our tunnel)" but the site returns Tunnel offline

cloudflared isn't running, or the tunnel UUID in `config.yml` doesn't match
the actual tunnel. Diagnose:

```bash
cf doctor                          # should say cloudflared on PATH + tunnel UUID
sudo systemctl status cloudflared
sudo systemctl restart cloudflared
cft status
```

### `cf adopt` opened my editor, I saved, and it still complains the .env is wrong

The editor save races with the rest of cf-stack only if `$EDITOR` exits
before the save completes (rare, but happens with some GUI editors). Re-run
`cf check`; if it's clean, then `cf publish --only <name>` will finish what
adopt started.

### Hand-edited `~/.cloudflared/config.yml` and now `cf publish` does weird things

Anything outside the `# >>> name >>>` ... `# <<< name <<<` marker blocks
becomes an "orphan" that `cft` won't manage. `cft list` shows them. To clean
up: `cft edit` to remove them by hand, or wrap them in marker blocks if you
want `cft` to manage them.

### Wrong workspace dir

```bash
# Quickest fix — set the env var for this session
export CF_PRODUCTS_DIR=/path/to/products
export CF_CODE_DIR=/path/to/code

# Permanent fix
$EDITOR ~/.config/cf/config
```

---

## 9. Configuration reference

### Workspace (`~/.config/cf/config`)

```env
CF_PRODUCTS_DIR=/home/you/products
CF_CODE_DIR=/home/you/code
```

Both can be overridden with environment variables of the same name, or with
`cf check --products /path` (and equivalents on other subcommands).

### Tunnel (`~/.cloudflared/`)

| File | Created by | Contents |
|---|---|---|
| `config.yml` | `cft init` (then `cft add`/`cft remove`) | Tunnel UUID, credentials path, ingress rules |
| `<uuid>.json` | `cloudflared tunnel create` (called by `cft init`) | Tunnel credentials — back this up if you can't recreate easily |
| `cert.pem` | `cloudflared tunnel login` (called by `cft init`) | OAuth-style cert for the cloudflared/Cloudflare account binding |
| `.env` | you, during or after `cft init` | `CLOUDFLARE_API_TOKEN=cfat_…`. Should be chmod 600. |

### Per-product (`~/products/<name>/infra/.env`)

See §5 above for the contract. cfd can draft this for you; you should at
minimum review and probably edit the hostnames before publishing.

### Installer

```bash
PREFIX=/usr/local ./install.sh        # default; needs sudo
PREFIX=$HOME/.local ./install.sh      # user-local; no sudo
./install.sh --check                  # dry run
./install.sh --no-cf                  # only install cft/cfb/cfd, skip master cf
```

---

## 10. Command quick reference

### The one-liner workflow

```bash
cf adopt ~/code/MY-APP
```

That's the whole thing. Five steps, you confirm at each.

### The four-line workflow (when you want to inspect first)

```bash
cfd scan ~/code/MY-APP                                   # look
cfd emit ~/code/MY-APP --format env \
    -o ~/products/MY-APP/infra/.env                      # draft
$EDITOR ~/products/MY-APP/infra/.env                     # adjust
cf check && cf publish --only MY-APP                     # check, then go
```

### The "I just want to publish what's already drafted" workflow

```bash
cf check                              # is everything clean?
cf publish                            # register every clean product
cf publish --only MY-APP -y           # or just one, non-interactively
```

### The "what's going on right now" workflow

```bash
cf list                               # tunnel + every product, at a glance
cf doctor                             # is the stack healthy?
cft sync --dry-run                    # would syncing DNS change anything?
```

### The "I want to unwind" workflow

```bash
cf remove MY-APP                      # remove tunnel + DNS for one product
# (.env file and source code untouched)
```

### Cheatsheet card

```
SCAN          cfd scan PATH                     read-only
CHECK         cf check                          read-only; exit 2 = conflicts
ADOPT         cf adopt PATH                     guided 5-step
PUBLISH       cf publish [--only NAME]          writes; confirms first
REMOVE        cf remove NAME                    unregisters
STATUS        cf list                           overview
HEALTH        cf doctor                         token + tools
RAW           cft / cfb / cfd                   power-user
```

That's the whole CLI. Everything else is flags.
