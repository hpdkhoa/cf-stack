# cf-tunnel — Cloudflare Tunnel CLI

A standalone host-level CLI for managing **one** Cloudflare Tunnel and
the Cloudflare DNS records that point at it. Designed for servers that
host multiple HTTP services on different subdomains via the same
tunnel — each service gets a labelled block in the shared config that
can be added/removed independently.

Single Python file. No package install. No third-party SDKs. Just
PyYAML and the Cloudflare REST API over stdlib HTTP.

## What it does

| Command | Action |
|---|---|
| `cft init --remote` | Adopt a dashboard tunnel that runs with `--token` (see [Remote tunnels](#remote-tunnels-made-in-the-dashboard-run-with---token)). |
| `cft init` | One-time setup: ensures cloudflared is installed, creates a tunnel, writes a fresh `~/.cloudflared/config.yml`, asks for an API token (saved to `~/.cloudflared/.env`, chmod 600), and installs a systemd service. |
| `cft add NAME --route HOST=URL [--route HOST=URL ...]` | Append an ingress block labelled `NAME` with one or more routes, then reconcile DNS. Idempotent — re-running with the same NAME replaces the block in place. |
| `cft remove NAME` | Strip the `NAME` block from config.yml and delete the matching CNAMEs from Cloudflare. |
| `cft list [--json]` | Show all registered services + their routes. |
| `cft show` | Print the raw config.yml. |
| `cft sync [--dry-run] [--no-reload]` | Reconcile DNS with config.yml (bidirectional — adds missing, deletes orphans). Use after editing config.yml by hand. |
| `cft reload` | SIGHUP cloudflared (no DNS change). |
| `cft status` | Tunnel UUID, systemd state, registered services. |
| `cft tunnels` | Every tunnel the API token can see, by account and name, with the one this machine runs marked. Explains a "Tunnel not found". |
| `cft edit` | Open config.yml in `$EDITOR`, then sync. |

## Quickstart

```bash
# Copy the directory anywhere on your server, then:
cd cf-tunnel
sudo ./install.sh                    # → /usr/local/bin/cft

cft init                             # walks you through cloudflared install + tunnel create

# Add a service — any HTTP service running on the host
cft add myapp \
  --route app.example.com=http://localhost:28080 \
  --route api.example.com=http://localhost:27080

cft add docs --route docs.example.com=http://localhost:9000

cft list
# Tunnel: 1234abcd-...-fedc4321
#
# myapp
#   · app.example.com   → http://localhost:28080
#   · api.example.com   → http://localhost:27080
#
# docs
#   · docs.example.com  → http://localhost:9000
```

Each `cft add` call:
1. Patches `~/.cloudflared/config.yml` between marker comments
2. Calls the Cloudflare API to create the missing CNAMEs
3. SIGHUPs cloudflared so it picks up the new ingress rules

## How DNS sync works

`cft sync` (called automatically by `add` and `remove`) is the heart of
the tool. It walks every `hostname:` in your config.yml and reconciles
Cloudflare DNS:

| Situation | Action |
|---|---|
| Hostname in config, missing from DNS | Creates a proxied CNAME → `<tunnel-uuid>.cfargotunnel.com` |
| Hostname in DNS pointing to **your** tunnel, not in config | Deletes the CNAME |
| Any other DNS record (A, MX, TXT, CNAMEs to other tunnels, etc.) | **Never touched** |

Other apps' DNS records on the same zone are completely safe — `cft`
only acts on CNAMEs whose content is exactly `<your-tunnel>.cfargotunnel.com`.

Idempotent. Bidirectional. Run `cft sync --dry-run` to preview.

## How service blocks are stored

`cft` adds named blocks between marker comments in config.yml so it
can find and remove them later. After two `cft add` calls, your
config looks like:

```yaml
tunnel: 1234abcd-...
credentials-file: /home/you/.cloudflared/1234abcd-....json

ingress:
  # >>> myapp >>>
  - hostname: app.example.com
    service: http://localhost:28080
    originRequest:
      httpHostHeader: app.example.com
  - hostname: api.example.com
    service: http://localhost:27080
    originRequest:
      httpHostHeader: api.example.com
  # <<< myapp <<<
  # >>> docs >>>
  - hostname: docs.example.com
    service: http://localhost:9000
  # <<< docs <<<
  - service: http_status:404  # catch-all — MUST stay last
```

The `originRequest.httpHostHeader` is added by default (most backends
that build absolute URLs from the `Host` header want this). Opt out
per-call with `--no-host-passthrough`.

You can also edit config.yml directly (in your $EDITOR, or
programmatically). `cft sync` will pick up any hand-rolled changes
without disturbing the labelled blocks — useful for advanced ingress
rules cft doesn't model yet (path-based routing, TLS overrides, etc.).

## Required Cloudflare API token

Create one at <https://dash.cloudflare.com/profile/api-tokens> using
the **"Edit zone DNS"** template, or a custom token with these scopes:

- **Permissions:** `Zone — DNS — Edit`
- **Zone Resources:** include the zones whose subdomains you'll
  tunnel (or "All zones" if you're not picky).

`cft init` prompts for the token and saves it to `~/.cloudflared/.env`
with chmod 600. You can also export `CLOUDFLARE_API_TOKEN` in your
shell — that takes precedence over the file.

## Output for scripting

```bash
cft list --json
```

```json
{
  "services": {
    "myapp": [
      {"hostname": "app.example.com", "service": "http://localhost:28080"},
      {"hostname": "api.example.com", "service": "http://localhost:27080"}
    ]
  },
  "orphans": [],
  "tunnel": "1234abcd-..."
}
```

`orphans` are hostnames in config.yml that aren't inside a `cft`-managed
block (e.g. you added them by hand with `cft edit`). They still get
DNS-synced, but `cft remove` won't touch them.

## File layout

```
cf-tunnel/
├── README.md          ← this file
├── cft                ← the CLI (single Python file, ~470 lines)
└── install.sh         ← copies cft to /usr/local/bin/, ensures PyYAML
```

After install:
```
/usr/local/bin/cft                                     ← installed binary
~/.cloudflared/
   ├── config.yml                                      ← managed by cft
   ├── <UUID>.json                                     ← tunnel credentials
   ├── cert.pem                                        ← cloudflared auth
   └── .env                                            ← API token (chmod 600)
```

## Remote tunnels (made in the dashboard, run with `--token`)

A tunnel made in the Zero Trust dashboard runs as `cloudflared tunnel run --token ...`.
The Windows service installer sets it up this way. Its ingress lives at Cloudflare, not
in `config.yml`. `cft` manages it through the API:

```bash
cft init --remote          # finds the token in the cloudflared service, keeps only its IDs
cft add toanglink --route link.example.com=http://127.0.0.1:8740
cft status                 # tunnel health, edge connections, the service state
```

- `cft init --remote` reads the token from the Windows service, the systemd unit, the
  macOS launch daemon, or `$TUNNEL_TOKEN`. It saves only `CLOUDFLARE_ACCOUNT_ID` and
  `CLOUDFLARE_TUNNEL_ID` to `.env`, never the token's secret. When it can't find a
  token, pass `--account ID --tunnel ID`.
- The API token needs **Account · Cloudflare Tunnel · Edit** besides Zone DNS Edit.
- The API keeps no comments, so labels live in `~/.cloudflared/cft-labels.json`.
  Routes made in the dashboard show as unlabelled. `cft remove` never touches them.
- `cft add` refuses a hostname that another label owns. It takes over an unlabelled
  route with the same hostname, and prints a warning when it does.
- Nothing to reload: Cloudflare sends the new ingress to cloudflared within seconds.
- `cft edit` opens the remote ingress as YAML and uploads it when you close the editor.
- When both IDs are in `.env`, cft uses the remote tunnel. Remove them to go back to
  `config.yml`.

## WebSocket services

Route a WebSocket server as `http://`: cloudflared upgrades the connection itself.
The edge closes a socket after about 100 s of silence, so the service should ping more
often. `cfd scan` notes WebSocket servers it finds in Go code.

## Windows

`cft` runs on Windows as `python cft ...`, with PyYAML installed (`pip install pyyaml`).
`cf` starts the tools through Python by itself. On a local-config tunnel, `cft reload`
restarts the `cloudflared` service, which needs an admin shell.

## Requirements

| | |
|---|---|
| OS | Linux (systemd recommended), macOS or Windows |
| Python | 3.8+ |
| Python deps | PyYAML (install.sh fetches it) |
| External | `cloudflared` binary (install.sh tells you how; `cft init` checks) |
| Cloudflare | An account with at least one zone, plus an API token |

## Troubleshooting

**`cft sync` says "No Cloudflare zone found for X"**  
The parent domain isn't in your Cloudflare account, or the API token
lacks Zone access. Check the token's "Zone Resources" scope.

**Site returns "Tunnel offline"**  
Either `cloudflared` is not running, or its config.yml's `tunnel:`
UUID doesn't match the actual tunnel. Check with `cft status` and
`cloudflared tunnel list`.

**DNS records appear but the route 502s**  
The hostname is registered correctly, but cloudflared can't reach the
local service. Verify `curl http://localhost:PORT/` works from the
host. Common causes: service crashed, wrong port in `cft add`,
service binding to `0.0.0.0` outside Docker (which works) vs binding
only inside a container (which doesn't from outside).

**I edited config.yml by hand — will `cft add` clobber it?**  
No. `cft add` only modifies the named block (or appends a new one).
Other edits are preserved. Run `cft sync` after manual edits to
update DNS.

**How do I delete the whole tunnel?**  
`cft` doesn't do this — it manages routes within a tunnel, not the
tunnel itself. Use `cloudflared tunnel delete <name>` directly.

## License & ownership

Standalone. Drop the `cf-tunnel/` directory anywhere — it doesn't
depend on any specific product. Multiple products on one server share
a single cloudflared tunnel by giving themselves different `cft add NAME`
labels.
