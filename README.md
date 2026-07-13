# cf-stack

A production-ready bundle of the three Cloudflare-tunnel orchestration tools,
plus a single `cf` UX on top so you don't have to remember which binary does
what.

## What you get

```
                                                  installed as
  ┌────────────────────────────────────────┐    /usr/local/bin
  │  cf      — task-shaped UX (this repo)  │ ← cf       (run this)
  │  ├─ cft  — single-tunnel writer        │ ← cft      (low-level)
  │  ├─ cfb  — multi-product orchestrator  │ ← cfb      (low-level)
  │  └─ cfd  — source-code scanner         │ ← cfd      (low-level)
  └────────────────────────────────────────┘
```

The `cf` CLI is the only thing you need to know. It dispatches to the three
underlying tools (which remain available as `cft` / `cfb` / `cfd` for power
users).

## Install

```bash
# Clone or extract the cf-stack tree, then:
cd cf-stack
sudo ./install.sh
```

The installer puts `cf`, `cft`, `cfb`, and `cfd` into `/usr/local/bin`
(override with `PREFIX=$HOME/.local ./install.sh`). It's idempotent — re-run
it any time to pull updates after `git pull`.

Other entry points:

```bash
./install.sh --check     # dry-run, no writes
make install             # same as ./install.sh
make uninstall           # remove all four binaries
make check               # dry-run via make
```

## First-time setup

```bash
cf setup
```

This walks you through `cft init` (cloudflared install, tunnel creation,
systemd service, Cloudflare API token) and creates your two workspace
directories: `~/products/` (live products this host serves) and `~/code/`
(source repos you might adopt later). Both paths are configurable; they're
saved to `~/.config/cf/config`.

## The interactive menu

Run `cf` with no arguments. You get a numbered menu of tasks:

```
cf — Cloudflare tunnel + product orchestrator
products: /home/you/products
code:     /home/you/code

What would you like to do?

  1. Setup        Initialize the tunnel and workspace (run once)
  2. Adopt        Bring a source repo under management
  3. List         Show tunnel status + all products
  4. Check        Pre-flight: find conflicts before publishing
  5. Publish      Register cleared products with the tunnel
  6. Remove       Unregister a product (source files untouched)
  7. Doctor       Verify all three tools are healthy
  q. quit
```

Each entry is a task verb, not a tool name. Pick the workflow; `cf` figures
out which of cft/cfb/cfd to invoke.

## Adopting a new product

The end-to-end workflow that takes a source-code directory and makes it live
on a Cloudflare hostname:

```bash
cf adopt                       # interactive — pick from ~/code/
cf adopt ~/code/my-new-app     # or specify the path
```

Or use the convenience wrapper:

```bash
./scripts/adopt.sh             # exactly the same as `cf adopt`
```

The adopt task does five things:

1. **Scan** — runs `cfd scan` on the source tree, finds Spring / Go / React /
   compose / K8s services and the ports + hostnames they declare.
2. **Name** — asks you what to call this product (default: source dir name).
3. **Draft** — writes `~/products/<name>/infra/.env` with `FRONTEND_PORT`,
   `BACKEND_PORT`, `APP_HOSTNAME`, etc. (won't overwrite an existing file
   without asking).
4. **Review** — opens the `.env` in `$EDITOR` so you can fill in anything
   cfd couldn't infer (typically hostnames if the source didn't declare them).
5. **Plan + apply** — runs `cfb plan` to surface port/hostname/DNS conflicts
   against everything else you've already published. If clean, offers to
   register with the tunnel right away (`cfb apply`).

## Day-to-day verbs

```bash
cf list                # tunnel status + all products + state per product
cf check               # cfb plan — pre-flight all products for conflicts
cf publish             # register every cleared product with the tunnel
cf publish --only X    # only that one
cf publish -y          # skip the confirmation
cf remove              # interactive picker of registered products
cf remove old-prototype
cf doctor              # verify cft + cfb + cfd are all healthy
```

## Power-user passthrough

Anything you want to do with the underlying tools, you can:

```bash
cf tunnel list                 # same as: cft list
cf tunnel sync --dry-run       # same as: cft sync --dry-run
cf bridge plan --json          # same as: cfb plan --json
cf discover scan ~/code/foo    # same as: cfd scan ~/code/foo
```

Or call them directly as `cft` / `cfb` / `cfd` — they're all on PATH.

## Directory layout

```
cf-stack/
├── install.sh            Master installer
├── Makefile              `make install`, `make uninstall`, etc.
├── bin/
│   └── cf                The master UX
├── tools/
│   ├── cf-tunnel/        cft + README + CHANGES
│   ├── cf-bridge/        cfb + README
│   └── cf-discover/      cfd + README
├── scripts/
│   ├── adopt.sh          Convenience wrapper for `cf adopt`
│   └── update.sh         Re-runs install.sh
└── docs/
    └── coordination.md   How cft / cfb / cfd compose (architecture detail)
```

On the host, after install:

```
/usr/local/bin/
├── cf                    The master UX
├── cft                   Single-tunnel writer
├── cfb                   Multi-product orchestrator
└── cfd                   Source-code scanner

~/.config/cf/config       Workspace paths (CF_PRODUCTS_DIR, CF_CODE_DIR)
~/.cloudflared/           Created by `cft init` — config.yml, credentials, token
~/products/               Your live products (one folder per product)
~/code/                   Source repos you might adopt later
```

## Configuration

`~/.config/cf/config` is a tiny key=value file:

```env
CF_PRODUCTS_DIR=/home/you/products
CF_CODE_DIR=/home/you/code
```

Both can also be set as environment variables, which override the config
file. Each `cf` subcommand also honours `--products` / `--code` flags when
applicable (passed through to `cfb`).

## What sits where

| Concern | File / dir | Owner |
|---|---|---|
| Tunnel ingress + DNS reconciliation | `~/.cloudflared/config.yml` | `cft` |
| Cloudflare API token | `~/.cloudflared/.env` | you (set during `cft init`) |
| Per-product env (ports + hostnames) | `~/products/<name>/infra/.env` | `cfd` drafts, you edit |
| Per-product runtime (compose, scripts) | `~/products/<name>/` | each product |
| Workspace paths | `~/.config/cf/config` | `cf setup` writes |
| Source repos awaiting adoption | `~/code/` | you |

## Reading order

1. This file — orientation.
2. `docs/manual.md` — full day-to-day manual with every verb, the
   scan → review → apply workflow, plan-report reading guide, and
   troubleshooting.
3. `docs/coordination.md` — how the three tools compose, ownership rules,
   anti-patterns to avoid.
4. `tools/cf-tunnel/README.md` — `cft` reference.
5. `tools/cf-bridge/README.md` — `cfb` reference.
6. `tools/cf-discover/README.md` — `cfd` reference, including which patterns
   each language detector recognises.

## Updating

```bash
git pull               # or however you sync this repo
./scripts/update.sh    # re-runs the installer
```

The installer is idempotent and overwrites the existing binaries in place.

## Uninstalling

```bash
make uninstall
# or:
sudo rm /usr/local/bin/{cf,cft,cfb,cfd}
```

This removes the four binaries. It does NOT touch `~/.cloudflared/`,
`~/products/`, or `~/code/` — those are yours. Run `cft remove <name>` first
for any registered products if you want to clean up their tunnel ingress and
DNS records before uninstalling.

## Exit codes

| Code | Meaning |
|---|---|
| `0` | Success |
| `1` | Error (missing dependency, bad path, etc.) |
| `2` | `cf check` / `cf publish` ran cleanly but found conflicts (suitable as a CI gate) |
| `130` | Interrupted (Ctrl-C) |
