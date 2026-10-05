# Changes

## v1.1 — Remote tunnels and Windows

- `cft init --remote` adopts a dashboard tunnel that runs with `--token`. It reads the
  account and tunnel IDs from the token in the cloudflared service and keeps nothing else.
- `add`, `remove`, `list`, `show`, `edit`, `sync` and `status` work on the remote
  ingress through the API. Labels live in `~/.cloudflared/cft-labels.json`.
- `add` refuses a hostname that another label owns.
- `sync` no longer posts the same CNAME twice when one hostname has several path rules.
- `status` shows the tunnel health and its edge connections, and reads the service state
  on Windows too.
- Windows: `reload` restarts the service, `edit` falls back to Notepad, and the output
  is UTF-8 so the marks don't crash a cp1252 console.
- `$CLOUDFLARE_API_TOKEN` now wins over `.env`, as the README always said.

## v1.0 — Standalone release

`cft` is now distributed as its own repository, independent of any specific
product. Code is unchanged from the version that previously shipped inside
`web-custom-v22/cf-tunnel/` — only the packaging is new.

The CLI itself has zero coupling to any product: all imports are stdlib +
PyYAML; configuration lives in `~/.cloudflared/`; product-specific shims
(if any) belong in each product's own `infra/scripts/` directory.

This release is part of a three-tool family for tunnelling self-hosted
products through Cloudflare:

- **`cft`** (this repo) — single-tunnel ingress + DNS reconciler. Adds /
  removes named service blocks in `~/.cloudflared/config.yml` and keeps
  Cloudflare DNS in sync.
- **`cf-bridge`** (`cfb`) — multi-product orchestrator. Scans a folder of
  products' `infra/.env` files, reports port and hostname conflicts before
  anything is registered, and calls `cft add` for cleared products.
- **`cf-discover`** (`cfd`) — source-code scanner. Reads Spring / Go /
  React / docker-compose / K8s sources and emits a draft `infra/.env`,
  shell script, or YAML spec.

Each tool is independently installable and can be used on its own.
