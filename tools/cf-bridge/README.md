# cf-bridge

A standalone multi-product orchestrator on top of [`cft`](../cf-tunnel/) (the
single-tunnel ingress/DNS reconciler). Where `cft` manages one cloudflared
tunnel, `cf-bridge` manages the *set* of products that share it.

## Why this exists

`cft` is great at "add this one service to my tunnel," but when you have a
folder full of products and you want to know:

- which ports each product wants to bind, and whether any of them collide
- which hostnames each product wants to publish, and whether any of those
  collide with each other, with another product already in the tunnel, or
  with DNS records that already exist in Cloudflare pointing somewhere else
- exactly what would happen if you went ahead and registered them all

...you need a higher-level view. That's `cfb`.

`cfb` never writes anything until you explicitly run `cfb apply`. It shells out
to `cft add` for the actual config + DNS reconciliation.

## Install

```bash
cd cf-bridge
sudo ./install.sh         # → /usr/local/bin/cfb
cfb doctor                # verifies cft + cloudflared + API token
```

Prerequisites: `cft` from the sibling `cf-tunnel/` project (and `cft init`
done once on this host), Python 3.8+, and `PyYAML`. The installer tries to
install PyYAML for you via your package manager or pip.

## The products directory

`cfb` expects a folder of products, each in its own subdirectory with an
`infra/.env` (or top-level `.env`) declaring its ports and hostnames. For
example:

```
~/products/
├── web-builder/
│   └── infra/.env       FRONTEND_PORT=8080  BACKEND_PORT=8081
│                        FRONTEND_URL=https://web.500kv.co
│                        VITE_API_BASE=https://api.web.500kv.co/api
├── docs-site/
│   └── infra/.env       FRONTEND_PORT=9000
│                        APP_HOSTNAME=docs.500kv.co
└── status-page/
    └── infra/.env       FRONTEND_PORT=9100
                         APP_HOSTNAME=status.500kv.co
```

### How env vars are interpreted

`cfb` reads every `KEY=VALUE` line from each product's env file and looks for:

| Variable pattern | Meaning |
|---|---|
| `*_PORT` (any `_PORT` suffix, all-caps) | A port this product binds on the host |
| `APP_HOSTNAME` + `FRONTEND_PORT` | Frontend route: `APP_HOSTNAME → http://localhost:FRONTEND_PORT` |
| `API_HOSTNAME` + `BACKEND_PORT` | Backend route: `API_HOSTNAME → http://localhost:BACKEND_PORT` |
| `FRONTEND_URL=https://host/...` | Falls back to using the host portion + `FRONTEND_PORT` if `APP_HOSTNAME` is missing |
| `VITE_API_BASE=https://host/...` | Falls back similarly with `BACKEND_PORT` |
| `<PREFIX>_HOSTNAME` + `<PREFIX>_PORT` | Generic pattern — any matching pair becomes a route |

This is forgiving by design — if you've been writing `infra/.env` files the way
the existing web-builder product does, they just work.

## Commands

### `cfb scan` — local read-only report

Walks the products folder, parses env files, reports all ports and hostnames
each product wants, and flags local conflicts (two products on the same port,
two products on the same hostname). Probes each port to see if it's currently
bound on the host.

```bash
cfb scan                          # uses ./products or ~/products
cfb scan --products ~/projects    # custom path
cfb scan --check-remote           # also queries Cloudflare DNS (slower)
cfb scan --json                   # machine-readable
```

### `cfb plan` — full pre-flight

`scan` plus:

- diff against `~/.cloudflared/config.yml` (is this hostname already in
  another product's `cft` block? is it an orphan?)
- look up every hostname in Cloudflare DNS (does the parent zone exist in
  this account? does a record already exist? does it point to *our* tunnel
  or somewhere else?)

Exits non-zero (2) if any conflicts. Run this in CI gates.

```bash
cfb plan                          # full pre-flight, human-readable
cfb plan --json                   # for scripting
```

### `cfb apply` — register cleared products

Runs the full plan, then calls `cft add` for every product with no conflicts.
Skips (and reports) anything that didn't clear. Interactive by default.

```bash
cfb apply                         # confirms each batch
cfb apply -y                      # non-interactive
cfb apply --only web-builder      # just one product
```

### `cfb status` — what's currently live

Shows the tunnel UUID, how many products are registered with `cft`, and which
hostnames belong to each. Verifies the Cloudflare API token.

### `cfb remove NAME` — unregister a product

Thin pass-through to `cft remove`. Kept here so you don't have to switch tools.

### `cfb doctor` — install sanity check

Verifies `cft`, `cloudflared`, `~/.cloudflared/config.yml`, and the Cloudflare
API token are all in working order.

## Example session

```
$ cfb plan --products ~/products
Planning against /home/me/products
Products directory scan — 3 product(s) discovered

Ports
  PRODUCT              VAR                PORT    STATUS
  web-builder          POSTGRES_PORT      5432    free
  web-builder          FRONTEND_PORT      8080    free
  web-builder          BACKEND_PORT       8081    free
  docs-site            FRONTEND_PORT      8080    CONFLICT — also claimed by: web-builder
  status-page          FRONTEND_PORT      9100    free

Hostnames (cloudflared routes)
  PRODUCT              HOSTNAME                                 → TARGET             STATUS
  web-builder          api.web.500kv.co                         http://localhost:8081  new — will be created
  web-builder          web.500kv.co                             http://localhost:8080  new — will be created
  docs-site            docs.500kv.co                            http://localhost:8080  new — will be created
  status-page          status.500kv.co                          http://localhost:9100  DNS-COLLISION  (A record points to '1.2.3.4')

Per-product summary
✓ web-builder — ready to publish
✗ docs-site — NOT ready
  port:     port 8080 also claimed by: web-builder:FRONTEND_PORT
✗ status-page — NOT ready
  host:     hostname status.500kv.co: DNS already points to '1.2.3.4' (A) — review before publishing

! Some products have conflicts. Review above, fix, then re-run `cfb plan`.
  When clean, run: cfb apply
```

Fix `docs-site` by changing its port, log into Cloudflare to remove or move
the stale `status.500kv.co` record, then re-run. When everything is green,
`cfb apply` registers them all.

## How it talks to `cft`

`cfb` doesn't reimplement DNS reconciliation. For everything that writes,
it shells out to:

```bash
cft add <product-name> --route HOST=URL [--route ...]
cft remove <product-name>
```

So `cft` remains the single writer of `~/.cloudflared/config.yml` and the
only thing that calls `POST /zones/.../dns_records`. `cfb`'s only writes go
through `cft`. Its reads (Cloudflare DNS, port probing, config parsing) are
purely read-only.

## Exit codes

- `0` — success, or `cfb plan` with no conflicts
- `1` — error (missing dependency, config not initialised, etc.)
- `2` — `cfb plan` ran cleanly but found conflicts
- `130` — interrupted

## Limitations and notes

- Port probing only catches "something is currently listening on this port."
  It can't tell you the *product* listening — if your own product is already
  running, you'll see `bound on host` and that's expected.
- Cloudflare DNS lookups skip silently if no API token is set, with a clear
  status of `remote-check skipped` in the report.
- Hostname comparison is case-insensitive, but otherwise exact: `app.foo.com`
  and `www.app.foo.com` are different hostnames.
- A product directory must have either `infra/.env` or `.env`. Subdirectories
  without one are silently ignored.

## Files this product touches

Reads only:
- `<products-dir>/*/infra/.env` (or `<products-dir>/*/.env`)
- `~/.cloudflared/config.yml`
- `~/.cloudflared/.env` (for the API token)
- Cloudflare API (zones + DNS records — GET only)

Writes:
- Nothing directly. All writes go through `cft add` / `cft remove`.
