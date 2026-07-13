<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>cf-stack — Manual (v1.1)</title>
<style>
  /* ── tokens ─────────────────────────────────────────────────────
     Subject: a three-layer Cloudflare-tunnel orchestrator (cft, cfb, cfd)
     unified behind a single `cf` UX. Identity: an operations reference for
     a host-side network tool — monospace-forward, gate-rail status, the
     same green/amber/red the product itself prints. Display = Syne;
     mono = JetBrains Mono.
  */
  :root{
    --bg:#0e1116; --bg-rail:#0a0d12; --panel:#141922; --panel-2:#1a212c;
    --ink:#e7ecf3; --ink-dim:#94a3b8; --ink-faint:#5b6776;
    --line:#222b38; --line-soft:#1a212c;
    --green:#3fb950; --amber:#d9a341; --red:#f06d6d;
    --cyan:#4cc2d6; --accent:#6ea8fe;
    --pre-bg:#080b10; --pre-border:var(--line);
    --pre-ink:#cfe0f2; --pre-cmt:var(--ink-faint);
    --pre-ok:var(--green); --pre-warn:var(--amber); --pre-bad:var(--red); --pre-hl:var(--cyan);
  }
  /* ── light theme ────────────────────────────────────────────────
     Warm paper, deep-slate ink. Unlike the gen-system reference,
     <pre> blocks ALSO go light here — they sit on the same warm paper as
     the body, with a slightly darker border so they remain visually
     distinct. Code colours are remapped to readable values on a light
     surface. */
  body.light{
    --bg:#f5f2ea;
    --bg-rail:#efeadd;
    --panel:#fbf9f3;
    --panel-2:#efeadd;
    --ink:#23262b;
    --ink-dim:#4f5560;
    --ink-faint:#8a8576;
    --line:#dcd5c4;
    --line-soft:#e4ddcc;
    --green:#15824f;
    --amber:#9a6313;
    --red:#c33b53;
    --cyan:#1f86a8;
    --accent:#3a63c8;
    /* pre goes LIGHT on light theme — explicit per request */
    --pre-bg:#fbf9f3;
    --pre-border:#d3cbb6;
    --pre-ink:#2a2f36;
    --pre-cmt:#8a8576;
    --pre-ok:#15824f;
    --pre-warn:#9a6313;
    --pre-bad:#c33b53;
    --pre-hl:#1f86a8;
  }
  body.light code{background:var(--panel-2); color:#1f4d6b}
  body.light a.inline{border-bottom-color:#9db4e0}
  body.light em{border-bottom-color:var(--ink-faint)}
  body.light pre{box-shadow:0 4px 18px rgba(60,50,30,.08)}
  body.light .gate{box-shadow:0 4px 18px rgba(60,50,30,.06)}
  body.light .card{box-shadow:0 4px 18px rgba(60,50,30,.05)}
  body.light .pill.now{border-color:#a9d3b6}
  body.light .pill.next{border-color:#e0c489}
  body.light .pill.box{border-color:#9fcdd9}

  /* theme toggle */
  .themebtn{display:inline-flex; align-items:center; gap:6px; margin-top:18px;
    font-family:"JetBrains Mono",monospace; font-size:11.5px; cursor:pointer;
    color:var(--ink-dim); background:var(--panel); border:1px solid var(--line);
    border-radius:7px; padding:6px 11px; letter-spacing:.03em; width:100%; justify-content:center}
  .themebtn:hover{color:var(--ink); border-color:var(--ink-faint)}

  *{box-sizing:border-box}
  html{scroll-behavior:smooth}
  body{
    margin:0; background:var(--bg); color:var(--ink);
    font-family:"JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace;
    font-size:15px; line-height:1.65; -webkit-font-smoothing:antialiased;
    transition:background .15s ease, color .15s ease;
  }
  @font-face{font-family:"Syne";src:local("Syne");font-display:swap}
  .wrap{display:grid; grid-template-columns:264px 1fr; min-height:100vh}

  /* sidebar */
  nav.toc{
    position:sticky; top:0; align-self:start; height:100vh; overflow-y:auto;
    background:var(--bg-rail); border-right:1px solid var(--line);
    padding:28px 20px 60px;
  }
  nav.toc .brand{font-family:"Syne",sans-serif; font-weight:800; font-size:20px;
    letter-spacing:-.01em; color:var(--ink); margin:0 0 2px}
  nav.toc .ver{color:var(--cyan); font-size:11.5px; letter-spacing:.04em; margin-bottom:24px}
  nav.toc a{display:block; color:var(--ink-dim); text-decoration:none; font-size:12.5px;
    padding:5px 10px; border-radius:6px; border-left:2px solid transparent; line-height:1.45}
  nav.toc a:hover{color:var(--ink); background:var(--panel)}
  nav.toc a.sub{padding-left:22px; color:var(--ink-faint); font-size:12px}
  nav.toc .grp{color:var(--ink-faint); font-size:10.5px; letter-spacing:.14em;
    text-transform:uppercase; margin:22px 0 6px 10px}

  /* main */
  main{padding:56px 7vw 120px; max-width:1040px}
  .eyebrow{color:var(--cyan); font-size:12px; letter-spacing:.18em; text-transform:uppercase}
  h1{font-family:"Syne",sans-serif; font-weight:800; font-size:clamp(30px,5vw,46px);
    line-height:1.05; letter-spacing:-.02em; margin:.3em 0 .2em}
  h2{font-family:"Syne",sans-serif; font-weight:800; font-size:27px; letter-spacing:-.01em;
    margin:64px 0 4px; padding-top:24px; border-top:1px solid var(--line)}
  h3{font-family:"Syne",sans-serif; font-weight:700; font-size:18px; margin:34px 0 6px; color:var(--ink)}
  h4{font-size:13px; letter-spacing:.04em; color:var(--cyan); margin:24px 0 6px; text-transform:uppercase}
  p{color:var(--ink-dim); margin:10px 0}
  strong{color:var(--ink); font-weight:600}
  em{color:var(--ink); font-style:normal; border-bottom:1px dotted var(--ink-faint)}
  a.inline{color:var(--accent); text-decoration:none; border-bottom:1px solid #2c4a86}
  code{background:var(--panel-2); color:#c8d6e8; padding:1px 6px; border-radius:4px; font-size:13px}
  .lede{color:var(--ink); font-size:17px; line-height:1.6; max-width:70ch; margin:18px 0 8px}
  .meta{color:var(--ink-faint); font-size:12px; margin-top:8px}

  /* gate rail callouts — green/amber/red */
  .gate{display:grid; grid-template-columns:14px 1fr; gap:14px; align-items:start;
    background:var(--panel); border:1px solid var(--line); border-radius:10px;
    padding:14px 18px; margin:18px 0}
  .gate .dot{width:10px;height:10px;border-radius:50%;margin-top:7px}
  .g-green .dot{background:var(--green); box-shadow:0 0 0 4px rgba(63,185,80,.12)}
  .g-amber .dot{background:var(--amber); box-shadow:0 0 0 4px rgba(217,163,65,.12)}
  .g-red .dot{background:var(--red); box-shadow:0 0 0 4px rgba(240,109,109,.12)}
  .gate p{margin:2px 0; color:var(--ink-dim)}
  .gate b{color:var(--ink)}

  /* pre — themed via tokens so light theme can swap the surface */
  pre{background:var(--pre-bg); border:1px solid var(--pre-border); border-radius:10px;
    padding:16px 18px; overflow-x:auto; margin:14px 0; line-height:1.55; font-size:13px;
    transition:background .15s ease, border-color .15s ease}
  pre code{background:none; padding:0; color:var(--pre-ink)}
  .cmt{color:var(--pre-cmt)}
  .ok{color:var(--pre-ok)} .warn{color:var(--pre-warn)} .bad{color:var(--pre-bad)} .hl{color:var(--pre-hl)}

  /* tables */
  table{width:100%; border-collapse:collapse; margin:18px 0; font-size:13px}
  th,td{text-align:left; padding:9px 12px; border-bottom:1px solid var(--line); vertical-align:top}
  th{color:var(--ink-faint); font-size:11px; letter-spacing:.08em; text-transform:uppercase; font-weight:600}
  td{color:var(--ink-dim)}
  td b{color:var(--ink)}
  .yes{color:var(--green)} .no{color:var(--red)} .partial{color:var(--amber)}

  /* numbered steps */
  .steps{counter-reset:s; list-style:none; padding:0; margin:16px 0}
  .steps li{counter-increment:s; position:relative; padding:0 0 16px 42px; color:var(--ink-dim)}
  .steps li::before{content:counter(s,decimal-leading-zero); position:absolute; left:0; top:-1px;
    font-family:"Syne",sans-serif; font-weight:800; color:var(--cyan); font-size:14px}
  .steps li::after{content:""; position:absolute; left:8px; top:22px; bottom:2px; width:1px; background:var(--line)}
  .steps li:last-child::after{display:none}

  /* paired panels */
  .twocol{display:grid; grid-template-columns:1fr 1fr; gap:16px; margin:14px 0}
  .threecol{display:grid; grid-template-columns:1fr 1fr 1fr; gap:16px; margin:14px 0}
  .card{background:var(--panel); border:1px solid var(--line); border-radius:10px; padding:16px 18px}
  .card h4{margin-top:0}
  .pill{display:inline-block; font-size:10.5px; letter-spacing:.06em; text-transform:uppercase;
    padding:2px 8px; border-radius:20px; border:1px solid var(--line); color:var(--ink-faint)}
  .pill.now{color:var(--green); border-color:#1f4427}
  .pill.next{color:var(--amber); border-color:#4a3a18}
  .pill.box{color:var(--cyan); border-color:#1d4049}

  hr{border:0; border-top:1px solid var(--line); margin:40px 0}
  .footnote{color:var(--ink-faint); font-size:12px; margin-top:40px; border-top:1px solid var(--line); padding-top:16px}

  @media (max-width:880px){
    .wrap{grid-template-columns:1fr} nav.toc{display:none}
    main{padding:40px 22px 90px} .twocol,.threecol{grid-template-columns:1fr}
  }
</style>
</head>
<body>
<div class="wrap">

<nav class="toc">
  <div class="brand">cf-stack</div>
  <div class="ver">MANUAL · v1.0</div>
  <button class="themebtn" id="themebtn" aria-label="Toggle light or dark theme">☀ Light</button>

  <div class="grp">Section 1 — Mental model</div>
  <a href="#what">What cf-stack is</a>
  <a href="#layers">The four binaries</a>
  <a href="#safety">Read vs. write verbs</a>
  <a href="#state">Where state lives</a>

  <div class="grp">Section 2 — Install &amp; setup</div>
  <a href="#install">Install</a>
  <a href="#setup">First-time setup</a>
  <a href="#token">Cloudflare API token</a>

  <div class="grp">Section 3 — Workflow</div>
  <a href="#scan-apply">Scan → check → apply</a>
  <a href="#adopt" class="sub">Guided (cf adopt)</a>
  <a href="#manual-flow" class="sub">Manual four-line</a>
  <a href="#plan-report">Reading a plan report</a>
  <a href="#source-needs">What your source needs</a>
  <a href="#env-contract">Editing infra/.env</a>

  <div class="grp">Section 4 — Daily ops</div>
  <a href="#daily">Daily commands</a>
  <a href="#backout">Backing out</a>
  <a href="#passthrough">Power-user passthrough</a>

  <div class="grp">Section 5 — Reference</div>
  <a href="#remote">Remote access: SSH &amp; RDP</a>
  <a href="#remote-ssh">Zero-Trust SSH</a>
  <a href="#remote-rdp">Browser-based RDP &amp; VNC</a>
  <a href="#remote-perms">Token &amp; hardening</a>
  <a href="#troubleshooting">Troubleshooting</a>
  <a href="#config">Configuration</a>
  <a href="#cheatsheet">Cheat sheet</a>
</nav>

<main>

  <div class="eyebrow">Operations Manual</div>
  <h1>cf-stack</h1>
  <p class="lede">A three-layer toolset for putting self-hosted products behind one
  Cloudflare Tunnel — <em>scan</em> any source repo, <em>check</em> what it would publish,
  <em>apply</em> only when you've reviewed. One UX (<code>cf</code>) over three composable
  tools (<code>cft</code> · <code>cfb</code> · <code>cfd</code>); reads never write, writes
  always confirm.</p>
  <p class="meta">v1.0 · Python 3.8+ · single external dep PyYAML · cloudflared 2024+</p>

  <div class="gate g-green">
    <div class="dot"></div>
    <div>
      <p><b>Read this first.</b> The safety property is structural: anything labelled
      <b>scan</b>, <b>check</b>, <b>list</b>, <b>plan</b>, <b>status</b>, or <b>doctor</b> is
      read-only. The verbs that write are <b>apply</b>, <b>publish</b>, <b>add</b>,
      <b>remove</b>, and <b>sync</b>. If your command name doesn't contain one of those write
      verbs, it cannot break anything.</p>
    </div>
  </div>

  <!-- ════════════════ SECTION 1 — MENTAL MODEL ════════════════ -->
  <h2 id="what">1 · What cf-stack is</h2>
  <p>One Cloudflare Tunnel, many self-hosted products. cf-stack is the orchestration layer
  that lets each new product join the same tunnel without you having to remember which
  config file, which DNS record, or which API endpoint you'd otherwise touch.</p>

  <div class="twocol">
    <div class="card">
      <h4>What it does</h4>
      <p>Reads your source code, infers ports + hostnames it would publish, cross-checks
      against everything you've already registered + against Cloudflare DNS, and only then
      writes the new ingress block + DNS records. Idempotent at every layer.</p>
    </div>
    <div class="card">
      <h4>What it doesn't do</h4>
      <p>Doesn't run your build, your processes, your <code>docker compose up</code>. Doesn't
      touch your source. Doesn't manage TLS (cloudflared owns that). Doesn't deploy code —
      it just makes a localhost port reachable on a public hostname.</p>
    </div>
  </div>

  <h2 id="layers">1.1 · The four binaries</h2>
  <p>Four executables on PATH after installation, in three layers — but you mostly only
  need the top one:</p>

  <pre><code>        <span class="hl">cf</span>            <span class="cmt">← UX surface; you mostly use this</span>
        │
        ├─→ <span class="hl">cfd</span>      <span class="cmt">← reads source code, never touches anything else</span>
        ├─→ <span class="hl">cfb</span>      <span class="cmt">← reads .env files + Cloudflare, calls cft to write</span>
        └─→ <span class="hl">cft</span>      <span class="cmt">← the only thing that writes config or DNS</span></code></pre>

  <table>
    <tr><th>Tool</th><th>Role</th><th>Touches</th></tr>
    <tr><td><code>cf</code></td><td><b>UX surface</b> — task-shaped verbs that dispatch to the three tools below.</td><td>nothing directly</td></tr>
    <tr><td><code>cfd</code></td><td><b>Discover</b> — static-analyses Spring / Go / React / RN / docker-compose / K8s source.</td><td>reads files; never network</td></tr>
    <tr><td><code>cfb</code></td><td><b>Bridge</b> — multi-product orchestrator; runs the conflict report, then delegates writes to cft.</td><td>reads <code>infra/.env</code>, reads Cloudflare</td></tr>
    <tr><td><code>cft</code></td><td><b>Tunnel</b> — the single writer to <code>~/.cloudflared/config.yml</code> and DNS.</td><td>writes config + DNS + SIGHUPs cloudflared</td></tr>
  </table>

  <h2 id="safety">1.2 · Read vs. write verbs</h2>
  <p>The safety boundary is the verb. Every command name maps cleanly to one side of the
  fence:</p>

  <div class="twocol">
    <div class="card">
      <h4>Read-only (always safe)</h4>
      <pre><code>cf list           cfd scan
cf check          cfd emit         <span class="cmt"># to stdout</span>
cf doctor         cfb plan
cft list          cfb status
cft show          cfb doctor
cft sync --dry-run</code></pre>
    </div>
    <div class="card">
      <h4>Write (asks first, unless <code>-y</code>)</h4>
      <pre><code>cf publish        cft add
cf remove         cft remove
cf adopt          cft sync         <span class="cmt"># no --dry-run</span>
cf setup          cfb apply</code></pre>
    </div>
  </div>

  <h2 id="state">1.3 · Where state lives</h2>
  <p>Three places, each owned by exactly one thing:</p>

  <table>
    <tr><th>Location</th><th>Owner</th><th>Contents</th></tr>
    <tr><td><code>~/.cloudflared/config.yml</code></td><td><code>cft</code></td><td>Ingress rules — which hostname routes to which localhost port</td></tr>
    <tr><td><code>~/.cloudflared/.env</code></td><td>you</td><td>Cloudflare API token (<code>chmod 600</code>)</td></tr>
    <tr><td><code>~/products/&lt;name&gt;/infra/.env</code></td><td>you (cfd drafts)</td><td>Ports and hostnames for one product</td></tr>
    <tr><td>Cloudflare DNS</td><td><code>cft</code></td><td>Proxied CNAMEs to your tunnel</td></tr>
    <tr><td><code>~/.config/cf/config</code></td><td><code>cf</code></td><td>Workspace paths (<code>CF_PRODUCTS_DIR</code>, <code>CF_CODE_DIR</code>)</td></tr>
  </table>

  <!-- ════════════════ SECTION 2 — INSTALL ════════════════ -->
  <h2 id="install">2 · Install</h2>
  <p>The master installer drops four binaries into <code>/usr/local/bin</code> (override with
  <code>PREFIX</code>) and is idempotent — re-run after any update.</p>

  <h4>Production install</h4>
  <pre><code>unzip cf-stack.zip
cd cf-stack
sudo ./install.sh                       <span class="cmt"># installs cf, cft, cfb, cfd</span></code></pre>

  <h4>Variants</h4>
  <pre><code>./install.sh --check                    <span class="cmt"># dry-run; prints what would happen</span>
PREFIX=$HOME/.local ./install.sh        <span class="cmt"># user-local prefix, no sudo</span>
./install.sh --no-cf                    <span class="cmt"># install cft/cfb/cfd only, skip master cf</span>
make install                            <span class="cmt"># same as ./install.sh</span>
make uninstall                          <span class="cmt"># remove all four binaries</span></code></pre>

  <div class="gate g-amber">
    <div class="dot"></div>
    <div>
      <p><b>PyYAML.</b> All three Python tools require it. The installer tries to install via
      <code>apt</code>/<code>dnf</code>/<code>yum</code>/<code>brew</code>/<code>pip3</code>
      in that order. If your distro is exotic, install it yourself first
      (<code>python3 -c "import yaml"</code> should succeed) and the installer will skip the
      auto-install step.</p>
    </div>
  </div>

  <h2 id="setup">2.1 · First-time setup</h2>
  <p>One command, walks you through everything:</p>

  <pre><code>cf setup</code></pre>

  <p>It does three things:</p>
  <ol class="steps">
    <li><b>cft init</b> — installs <code>cloudflared</code>, creates a named tunnel, writes
    <code>~/.cloudflared/config.yml</code> with a catch-all rule, asks for your Cloudflare
    API token, and installs the systemd service. You'll need a token in hand before this
    step (see <a class="inline" href="#token">2.2</a>).</li>
    <li><b>Workspace</b> — asks where live products live (default
    <code>~/products</code>) and where source repos live (default <code>~/code</code>).
    Saves both to <code>~/.config/cf/config</code>.</li>
    <li><b>Doctor</b> — runs the full health check to confirm the chain works end-to-end.</li>
  </ol>

  <h2 id="token">2.2 · Cloudflare API token</h2>
  <p>Two token kinds work; cf-stack auto-detects which one you have.</p>

  <div class="twocol">
    <div class="card">
      <h4>User API Token <span class="pill">/profile/api-tokens</span></h4>
      <p>Older, more common kind. Created at
      <code>dash.cloudflare.com/profile/api-tokens</code>. Verifies at <code>/user/tokens/verify</code>.</p>
    </div>
    <div class="card">
      <h4>Account-Owned Token <span class="pill box">cfat_…</span></h4>
      <p>Newer kind. Created at <code>dash.cloudflare.com/&lt;account&gt;/api-tokens</code>.
      Verifies at <code>/accounts/{aid}/tokens/verify</code>. cf-stack discovers the account
      automatically.</p>
    </div>
  </div>

  <p>Either way, the token needs <b>two zone-level permissions</b> on the domains you'll
  tunnel through:</p>

  <table>
    <tr><th>Resource</th><th>Permission group</th><th>Permission</th></tr>
    <tr><td><code>Zone</code></td><td><code>Zone</code></td><td><code>Read</code></td></tr>
    <tr><td><code>Zone</code></td><td><code>DNS</code></td><td><code>Edit</code></td></tr>
  </table>

  <p>Account-level scopes (Account DNS Settings, DNS Firewall, DNS View, etc.) are
  <em>different</em> permissions — they don't grant the <code>/zones/…</code> endpoints
  cf-stack actually calls. A token with only account-level DNS scopes will appear "active"
  but every cf-stack write will fail. Get the two zone rows above and you're set.</p>

  <h4>Verify before committing</h4>
  <pre><code>TOKEN='cfat_paste_here'
curl -s -H "Authorization: Bearer $TOKEN" \
  https://api.cloudflare.com/client/v4/user/tokens/verify
<span class="cmt"># If that returns Invalid (for account-owned tokens, expected),</span>
<span class="cmt"># try the account-scoped path:</span>
ACCOUNT_ID='your-account-id'
curl -s -H "Authorization: Bearer $TOKEN" \
  https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/tokens/verify

<span class="cmt"># When one of them returns "success":true, write it to disk:</span>
printf 'CLOUDFLARE_API_TOKEN=%s\n' "$TOKEN" &gt; ~/.cloudflared/.env
chmod 600 ~/.cloudflared/.env
cf doctor</code></pre>

  <div class="gate g-amber">
    <div class="dot"></div>
    <div>
      <p><b>Why <code>printf</code>, not <code>echo</code>.</b> Terminal pastes occasionally
      insert a U+00A0 non-breaking space that looks identical to a normal space but breaks
      the token. Using <code>printf</code> with the token in single-quotes avoids any shell
      interpretation. If <code>cf doctor</code> says invalid but a direct
      <code>curl</code> says active, your file has a stray character.</p>
    </div>
  </div>

  <!-- ════════════════ SECTION 3 — WORKFLOW ════════════════ -->
  <h2 id="scan-apply">3 · Scan → check → apply</h2>
  <p>The core workflow. Two ways to run it — guided (one command, prompts at each step) or
  manual (four explicit commands you can inspect between).</p>

  <h3 id="adopt">3.1 · Guided — <code>cf adopt</code></h3>
  <pre><code>cf adopt ~/code/MY-APP</code></pre>

  <ol class="steps">
    <li><b>Scan.</b> <code>cfd</code> walks the source tree and prints every service it
    finds — kind, ports, hostnames, with a confidence label per finding. Nothing is written.</li>
    <li><b>Name.</b> Asks what to call this product. Default is the source dir name.</li>
    <li><b>Draft.</b> Writes <code>~/products/&lt;name&gt;/infra/.env</code> with the
    detected values. Refuses to overwrite an existing file without confirmation.</li>
    <li><b>Review.</b> Opens that <code>.env</code> in <code>$EDITOR</code> so you can
    correct anything <code>cfd</code> got wrong or fill in hostnames it couldn't infer.
    Answer <code>n</code> to skip the editor if the draft already looks right.</li>
    <li><b>Plan + apply.</b> Runs <code>cfb plan</code> to surface conflicts. If clean,
    asks whether to register with the tunnel. Answering <code>n</code> saves the
    <code>.env</code> but doesn't touch the tunnel — you can come back later with
    <code>cf publish</code>.</li>
  </ol>

  <div class="gate g-green">
    <div class="dot"></div>
    <div>
      <p><b>Safe by default.</b> If the plan reports conflicts, <code>cf adopt</code> stops
      before the publish step regardless of what you'd answer. Nothing reaches Cloudflare
      until both <i>(a)</i> the plan is clean and <i>(b)</i> you said yes.</p>
    </div>
  </div>

  <h3 id="manual-flow">3.2 · Manual — four explicit commands</h3>
  <p>When you want to inspect the draft before letting it land in your products tree, or to
  script the workflow:</p>

  <pre><code><span class="cmt"># 1. Read-only scan; no files written</span>
cfd scan ~/code/MY-APP

<span class="cmt"># 2. Draft the .env (writes ONE local file in your products tree)</span>
mkdir -p ~/products/MY-APP/infra
cfd emit ~/code/MY-APP --format env -o ~/products/MY-APP/infra/.env

<span class="cmt"># 3. Edit by hand — usually just fill in APP_HOSTNAME / API_HOSTNAME</span>
$EDITOR ~/products/MY-APP/infra/.env

<span class="cmt"># 4. Plan, then apply — only step 4b writes</span>
cf check
cf publish --only MY-APP</code></pre>

  <p><code>cfd emit</code> can also produce other formats — useful for review:</p>

  <pre><code>cfd emit ~/code/MY-APP --format yaml      <span class="cmt"># structured spec for human review</span>
cfd emit ~/code/MY-APP --format sh        <span class="cmt"># a shell script of `cft add` commands</span>
cfd emit ~/code/MY-APP --format env       <span class="cmt"># the infra/.env contract</span></code></pre>

  <h2 id="plan-report">3.3 · Reading a plan report</h2>
  <p><code>cf check</code> produces three sections. Exit code <code>0</code> means every
  product is publish-ready; <code>2</code> means at least one conflict and
  <code>cf publish</code> will skip those.</p>

  <h4>Ports table</h4>
  <pre><code>Ports
  PRODUCT              VAR                PORT    STATUS
  web-builder          FRONTEND_PORT      8080    <span class="ok">free</span>
  docs-site            FRONTEND_PORT      8080    <span class="bad">CONFLICT — also claimed by: web-builder:FRONTEND_PORT</span>
  status-page          FRONTEND_PORT      9100    <span class="warn">bound on host (may be this product running, or something else)</span>
  web-builder          POSTGRES_PORT      5432    <span class="ok">free</span></code></pre>

  <table>
    <tr><th>Status</th><th>Meaning</th><th>Action</th></tr>
    <tr><td><b class="yes">free</b></td><td>Nothing is listening on that port right now.</td><td>none</td></tr>
    <tr><td><b class="partial">bound on host</b></td><td>Something is listening. Often it's the product itself.</td><td>verify it's yours</td></tr>
    <tr><td><b class="no">CONFLICT</b></td><td>Two products in your workspace want the same port.</td><td>change one of them</td></tr>
  </table>

  <h4>Hostnames table</h4>
  <pre><code>Hostnames (cloudflared routes)
  PRODUCT              HOSTNAME                      → TARGET                  STATUS
  web-builder          web.500kv.co                  http://localhost:8080      <span class="ok">new — will be created</span>
  web-builder          api.web.500kv.co              http://localhost:8081      <span class="ok">live (CNAME to our tunnel)</span>
  docs-site            web.500kv.co                  http://localhost:9000      <span class="bad">CONFLICT (hostname also claimed by: web-builder)</span>
  status-page          status.500kv.co               http://localhost:9100      <span class="bad">DNS-COLLISION (A record points to '1.2.3.4')</span>
  other-thing          legacy.500kv.co               http://localhost:7000      <span class="warn">hostname already in config.yml as an orphan</span></code></pre>

  <table>
    <tr><th>Status</th><th>Meaning</th><th>Action</th></tr>
    <tr><td><b class="yes">new — will be created</b></td><td>First time we'd register this. CNAME will be created.</td><td>none</td></tr>
    <tr><td><b class="yes">live (CNAME to our tunnel)</b></td><td>Already under this product's block. Idempotent re-add.</td><td>none</td></tr>
    <tr><td><b class="no">CONFLICT</b></td><td>Two products want this hostname.</td><td>change one's hostname</td></tr>
    <tr><td><b class="no">DNS-COLLISION</b></td><td>Cloudflare already has a non-tunnel record for this hostname.</td><td>delete/move the existing DNS record</td></tr>
    <tr><td><b class="partial">orphan</b></td><td>Present in <code>config.yml</code> outside any cf-managed marker block.</td><td><code>cft edit</code> to clean up</td></tr>
    <tr><td><b class="no">zone not in CF account</b></td><td>Parent domain isn't in any zone your token can see.</td><td>fix the hostname or the token scope</td></tr>
    <tr><td><b class="partial">remote-check skipped</b></td><td>No API token set; only local checks ran.</td><td>set <code>CLOUDFLARE_API_TOKEN</code></td></tr>
  </table>

  <h4>Per-product summary</h4>
  <pre><code>Per-product summary
<span class="ok">✓ web-builder — ready to publish</span>
<span class="bad">✗ docs-site — NOT ready</span>
  port:     port 8080 (FRONTEND_PORT) also claimed by: web-builder:FRONTEND_PORT
  host:     hostname web.500kv.co also claimed by: web-builder
<span class="bad">✗ status-page — NOT ready</span>
  host:     hostname status.500kv.co: DNS already points to '1.2.3.4' (A) — review before publishing</code></pre>

  <h2 id="source-needs">3.4 · What your source needs</h2>

  <div class="gate g-green">
    <div class="dot"></div>
    <div>
      <p><b>Nothing inside your source code needs to change.</b> <code>cfd</code> reads files
      your project <i>already has</i> for its own framework's reasons — Spring's
      <code>application.yml</code>, Vite's <code>vite.config.js</code>, Compose's
      <code>docker-compose.yml</code>, your K8s manifests. There are no annotations or
      markers to add.</p>
    </div>
  </div>

  <h4>What cfd reads (you don't write any of this)</h4>
  <table>
    <tr><th>File</th><th>What cfd extracts</th><th>Why your source has it anyway</th></tr>
    <tr><td><code>pom.xml</code> / <code>build.gradle</code></td><td>confirms Spring project</td><td>Maven/Gradle build system</td></tr>
    <tr><td><code>application*.yml/properties</code></td><td><code>server.port</code></td><td>Spring's own config</td></tr>
    <tr><td><code>go.mod</code></td><td>confirms Go project</td><td>Go's module system</td></tr>
    <tr><td><code>*.go</code></td><td><code>http.ListenAndServe(":N", …)</code> and similar</td><td>your actual server code</td></tr>
    <tr><td><code>package.json</code></td><td>confirms React/Vite/Next/CRA/RN</td><td>Node's package manifest</td></tr>
    <tr><td><code>vite.config.*</code></td><td><code>server.port</code></td><td>Vite's own config</td></tr>
    <tr><td><code>.env</code> / <code>.env.local</code></td><td><code>PORT</code>, <code>VITE_PORT</code></td><td>React's own conventions</td></tr>
    <tr><td><code>docker-compose.yml</code></td><td><code>services.*.ports</code> (handles <code>${VAR:-default}</code>)</td><td>Compose's own config</td></tr>
    <tr><td><code>k8s/*.yml</code></td><td>Service ports + Ingress hostnames</td><td>K8s manifests you'd write regardless</td></tr>
  </table>

  <h4>What cf-stack itself owns</h4>
  <p>One file per product: <code>~/products/&lt;name&gt;/infra/.env</code>. <code>cfd emit
  --format env</code> drafts it; you review and edit. It lives in your products tree, not
  inside your source repo — it's deployment metadata for <i>this host</i>, not part of your
  application.</p>

  <h2 id="env-contract">3.5 · Editing <code>infra/.env</code></h2>
  <p>The contract <code>cfb</code> reads is small. Everything else in the file is ignored,
  which is convenient because most products already have other env vars there for their own
  use.</p>

  <table>
    <tr><th>Variable</th><th>Meaning</th></tr>
    <tr><td><code>FRONTEND_PORT</code></td><td>Host port the public frontend binds on</td></tr>
    <tr><td><code>BACKEND_PORT</code></td><td>Host port the public backend binds on</td></tr>
    <tr><td><code>POSTGRES_PORT</code> (or any <code>*_PORT</code>)</td><td>Other host ports — reported for collision detection only, not tunnelled</td></tr>
    <tr><td><code>APP_HOSTNAME</code></td><td>Hostname → <code>http://localhost:$FRONTEND_PORT</code></td></tr>
    <tr><td><code>API_HOSTNAME</code></td><td>Hostname → <code>http://localhost:$BACKEND_PORT</code></td></tr>
    <tr><td><code>FRONTEND_URL=https://host/…</code></td><td>Falls back to <code>APP_HOSTNAME</code> if not set</td></tr>
    <tr><td><code>VITE_API_BASE=https://host/…</code></td><td>Falls back to <code>API_HOSTNAME</code> if not set</td></tr>
    <tr><td><code>&lt;PREFIX&gt;_HOSTNAME</code> + <code>&lt;PREFIX&gt;_PORT</code></td><td>Generic pair — <code>SVC_HOSTNAME</code> + <code>SVC_PORT</code> becomes a route</td></tr>
  </table>

  <h4>Complete example</h4>
  <pre><code><span class="cmt"># Ports the product binds locally — must be unique across the host</span>
FRONTEND_PORT=8080
BACKEND_PORT=8081
POSTGRES_PORT=5432

<span class="cmt"># Public hostnames — these become the tunnel routes</span>
APP_HOSTNAME=web.500kv.co
API_HOSTNAME=api.web.500kv.co

<span class="cmt"># Anything else here is ignored by cf-stack but used by your product</span>
POSTGRES_PASSWORD=hunter2
JWT_SECRET=...</code></pre>

  <p>After editing, re-run <code>cf check</code> to see what changed.</p>

  <!-- ════════════════ SECTION 4 — DAILY OPS ════════════════ -->
  <h2 id="daily">4 · Daily commands</h2>
  <p>Every verb runs as <code>cf &lt;verb&gt;</code>. Add <code>--help</code> to any one
  for its flags.</p>

  <table>
    <tr><th>Verb</th><th>What it does</th><th>Writes?</th></tr>
    <tr><td><code>cf</code></td><td>Interactive menu of every task below</td><td>depends on choice</td></tr>
    <tr><td><code>cf setup</code></td><td>First-time host setup — <code>cft init</code> + workspace paths</td><td>yes</td></tr>
    <tr><td><code>cf adopt [SRC]</code></td><td>Walk a source repo through scan → draft → review → plan → apply</td><td>yes at step 5</td></tr>
    <tr><td><code>cf list</code></td><td>Tunnel status + every product in your workspace with state</td><td>no</td></tr>
    <tr><td><code>cf check</code></td><td>Dry-run: report port + hostname + DNS conflicts</td><td>no</td></tr>
    <tr><td><code>cf publish</code></td><td>Register every cleared product with the tunnel</td><td>yes</td></tr>
    <tr><td><code>cf publish --only NAME</code></td><td>Same, but just that one product</td><td>yes</td></tr>
    <tr><td><code>cf publish -y</code></td><td>Skip the confirmation prompt</td><td>yes</td></tr>
    <tr><td><code>cf remove [NAME]</code></td><td>Unregister a product (interactive picker if NAME omitted)</td><td>yes</td></tr>
    <tr><td><code>cf doctor</code></td><td>Verify all three tools + token are healthy</td><td>no</td></tr>
  </table>

  <h2 id="backout">4.1 · Backing out</h2>
  <p>Undo at every stage. Run the right column when the left column has happened:</p>

  <table>
    <tr><th>Stage reached</th><th>How to back out</th></tr>
    <tr><td><code>cfd scan</code> ran</td><td>nothing to undo; it doesn't write</td></tr>
    <tr><td><code>cfd emit</code> to stdout</td><td>nothing to undo</td></tr>
    <tr><td><code>cfd emit -o file</code> wrote a draft</td><td><code>rm</code> the file, or edit it</td></tr>
    <tr><td><code>cf adopt</code> wrote .env but didn't publish</td><td><code>rm -rf ~/products/&lt;name&gt;</code></td></tr>
    <tr><td><code>cf check</code> reported conflicts</td><td>nothing happened — fix the .env</td></tr>
    <tr><td><code>cf publish</code> ran successfully</td><td><code>cf remove &lt;name&gt;</code></td></tr>
    <tr><td><code>cft add</code> ran directly</td><td><code>cft remove &lt;name&gt;</code></td></tr>
    <tr><td>You hand-edited <code>config.yml</code></td><td><code>cft sync --dry-run</code>, then <code>cft sync</code></td></tr>
  </table>

  <div class="gate g-amber">
    <div class="dot"></div>
    <div>
      <p><b><code>cf remove</code> does not stop your processes.</b> It deletes the tunnel
      ingress + DNS record, leaving the product's <code>infra/.env</code> file and your
      Docker/systemd processes alone. If you want a product fully gone, also bring it down
      yourself (<code>docker compose down</code>, <code>systemctl stop</code>, etc.) and
      <code>rm -rf ~/products/&lt;name&gt;</code> after.</p>
    </div>
  </div>

  <h2 id="passthrough">4.2 · Power-user passthrough</h2>
  <p>The lower-level tools stay on PATH; <code>cf</code> forwards to them when you want to
  drop a layer:</p>

  <pre><code>cf tunnel list                <span class="cmt"># same as: cft list</span>
cf tunnel sync --dry-run      <span class="cmt"># same as: cft sync --dry-run</span>
cf bridge plan --json         <span class="cmt"># same as: cfb plan --json (for CI)</span>
cf discover scan ~/code/foo   <span class="cmt"># same as: cfd scan ~/code/foo</span></code></pre>

  <p>Or call <code>cft</code> / <code>cfb</code> / <code>cfd</code> directly — both
  styles work.</p>

  <h4>Useful direct-tool incantations</h4>
  <pre><code><span class="cmt"># Show only the resolved config file</span>
cft show

<span class="cmt"># See what DNS changes would happen, without doing them</span>
cft sync --dry-run

<span class="cmt"># Force a config reload without touching DNS</span>
cft reload

<span class="cmt"># Get a machine-readable plan for CI gates</span>
cfb plan --products ~/products --json | jq '.products[] | select(.clean == false)'

<span class="cmt"># Scan every subdirectory of a parent (e.g. a monorepo workspace)</span>
cfd scan-many ~/code</code></pre>

  <!-- ════════════════ SECTION 5 — REFERENCE ════════════════ -->
  <h2 id="troubleshooting">5 · Troubleshooting</h2>

  <h4>API token verifies as invalid</h4>
  <pre><code>cf doctor
<span class="bad">✗ API token: Cloudflare API (GET /user/tokens/verify): Invalid API Token</span></code></pre>
  <p>Three causes, in order of likelihood:</p>
  <ol class="steps">
    <li><b>Stray character in the file.</b> <code>cat -A ~/.cloudflared/.env</code> —
    look for trailing whitespace, <code>^M</code>, or hidden characters. Rewrite with
    <code>printf 'CLOUDFLARE_API_TOKEN=%s\n' "$TOKEN" &gt; ~/.cloudflared/.env</code>.</li>
    <li><b>Wrong permission scope.</b> Token has account-level DNS scopes but not the
    zone-level <code>Zone:Read</code> + <code>DNS:Edit</code> pair. Re-create with the
    right scopes.</li>
    <li><b>Token revoked or expired.</b> Check the Cloudflare dashboard. Roll the token to
    get a new value with same permissions.</li>
  </ol>

  <h4>Plan reports remote-check skipped for every hostname</h4>
  <p><code>CLOUDFLARE_API_TOKEN</code> is not set, or the file isn't readable. The local
  conflict checks (port collisions, hostname collisions across products, entries in
  <code>config.yml</code>) still run; only the remote DNS check is skipped. Set the token
  in <code>~/.cloudflared/.env</code> and re-run.</p>

  <h4>cft add failed during cf publish</h4>
  <p>The product cleared <code>cf check</code> but the actual write failed. Common
  causes:</p>
  <ul>
    <li>Token's zone scope doesn't include this hostname's domain</li>
    <li>DNS changed between check and publish (someone added a record manually)</li>
    <li>cloudflared isn't running — <code>sudo systemctl status cloudflared</code></li>
  </ul>
  <p>Diagnose with <code>cft sync --dry-run</code>, fix, and re-run <code>cf
  publish</code> — it's idempotent.</p>

  <h4>Hostname is "live" but site returns Tunnel offline</h4>
  <pre><code>cf doctor                          <span class="cmt"># cloudflared running? tunnel UUID matches?</span>
sudo systemctl status cloudflared
sudo systemctl restart cloudflared
cft status</code></pre>

  <h4>Hand-edited config.yml broke things</h4>
  <p>Anything outside the <code># &gt;&gt;&gt; name &gt;&gt;&gt;</code> marker blocks
  becomes an "orphan" that <code>cft</code> won't manage. <code>cft list</code> shows them.
  Clean up with <code>cft edit</code> (removes by hand) or wrap them in marker blocks if you
  want <code>cft</code> to manage them.</p>

  <h2 id="config">5.1 · Configuration reference</h2>

  <h4>Workspace (<code>~/.config/cf/config</code>)</h4>
  <pre><code>CF_PRODUCTS_DIR=/home/you/products
CF_CODE_DIR=/home/you/code</code></pre>
  <p>Both can be overridden via environment variables of the same name, or via
  <code>--products</code> / <code>--code</code> on the relevant subcommands.</p>

  <h4>Tunnel (<code>~/.cloudflared/</code>)</h4>
  <table>
    <tr><th>File</th><th>Created by</th><th>Contents</th></tr>
    <tr><td><code>config.yml</code></td><td><code>cft init</code></td><td>Tunnel UUID, credentials path, ingress rules</td></tr>
    <tr><td><code>&lt;uuid&gt;.json</code></td><td><code>cloudflared tunnel create</code></td><td>Tunnel credentials — back up if you can't easily recreate</td></tr>
    <tr><td><code>cert.pem</code></td><td><code>cloudflared tunnel login</code></td><td>OAuth-style cert for the cloudflared/Cloudflare binding</td></tr>
    <tr><td><code>.env</code></td><td>you</td><td><code>CLOUDFLARE_API_TOKEN=cfat_…</code>. Must be <code>chmod 600</code>.</td></tr>
  </table>

  <h2 id="cheatsheet">5.2 · Cheat sheet</h2>
  <div class="card">
    <pre><code>SCAN          cfd scan PATH                     <span class="cmt">read-only</span>
CHECK         cf check                          <span class="cmt">read-only; exit 2 = conflicts</span>
ADOPT         cf adopt PATH                     <span class="cmt">guided 5-step</span>
PUBLISH       cf publish [--only NAME]          <span class="cmt">writes; confirms first</span>
REMOVE        cf remove NAME                    <span class="cmt">unregisters</span>
STATUS        cf list                           <span class="cmt">overview</span>
HEALTH        cf doctor                         <span class="cmt">token + tools</span>
SSH           cf remote ssh NAME --hostname H --allow EMAIL   <span class="cmt">Access-gated</span>
RDP           cf remote rdp NAME --ip IP --domain D --allow EMAIL <span class="cmt">browser-based</span>
VNC           cf remote vnc NAME --ip IP --domain D --allow EMAIL <span class="cmt">Linux GUI in browser</span>
DRY-RUN       cf remote ... --plan              <span class="cmt">read-only; prints API calls</span>
RAW           cft / cfb / cfd                   <span class="cmt">power-user</span></code></pre>
  </div>

  <p class="footnote">cf-stack v1.0 · the three tools (<code>cft</code> · <code>cfb</code>
  · <code>cfd</code>) are independently versioned and individually installable; <code>cf</code>
  is the unified UX layer added in v1.0. Source and the full architectural rationale live
  alongside this manual at <code>docs/coordination.md</code>.</p>


  <h2 id="remote">6 · Remote access: SSH &amp; browser RDP (cfr)</h2>
  <p>v1.1 adds a fourth primitive, <code>cfr</code> (<em>cf-remote</em>), reachable as
  <code>cf remote …</code>. Where <code>cft</code> publishes HTTP apps, <code>cfr</code> publishes
  <em>remote access</em> — and every hostname it creates sits behind a Cloudflare Access
  allow-list. Nothing it makes answers to the whole internet: Access applications are
  deny-by-default, and <code>cfr</code> refuses to run without at least one
  <code>--allow EMAIL</code>.</p>
  <p>Two supporting changes ship with it: <code>cft</code> now accepts
  <code>ssh://</code>, <code>rdp://</code>, <code>vnc://</code> and <code>tcp://</code> route
  services (previously only http/https), and it no longer emits the HTTP-only
  <code>httpHostHeader</code> for non-HTTP services. Every <code>cfr</code> write verb takes
  <code>--plan</code>, which prints the exact API calls and writes nothing — the same
  read-vs-write contract as the rest of the stack.</p>

  <h2 id="remote-ssh">6.1 · Zero-Trust SSH</h2>
  <p>One command creates the ingress route (via <code>cft</code>, so config.yml, DNS and the
  reload all follow the normal path) and puts an identity wall in front of it:</p>
  <pre><code>cf remote ssh mybox --hostname ssh.example.com --allow you@example.com
<span class="cmt"># 1. ingress: ssh.example.com → ssh://localhost:22   (cft add)</span>
<span class="cmt"># 2. Access app on that hostname, allow-list = your email(s)</span>
<span class="cmt"># 3. prints the client-side ~/.ssh/config block</span></code></pre>
  <p>On each client machine, once:</p>
  <pre><code>Host ssh.example.com
  ProxyCommand cloudflared access ssh --hostname %h
  User youruser</code></pre>
  <p>Connecting opens a browser SSO prompt <em>before any SSH bytes flow</em>. Port 22 is
  never exposed; an attacker scanning the hostname meets Cloudflare Access, not sshd.
  Flags: <code>--port</code> (non-22 sshd), <code>--session</code> (Access session length,
  default 24h), <code>--user</code> (cosmetic, for the printed config), repeatable
  <code>--allow</code>.</p>

  <h2 id="remote-rdp">6.2 · Browser-based RDP &amp; VNC</h2>
  <p>Clientless RDP straight from Cloudflare — users need only a browser, and the Windows
  box needs no exposed 3389. This is Access for Infrastructure (free for teams under 50
  users), and it is <em>not</em> an ingress rule: it is built from four Zero-Trust objects,
  which <code>cfr</code> creates in order, idempotently (each step reuses what already
  exists):</p>
  <pre><code>cf remote rdp winbox --ip 10.0.0.5 --domain rdp.example.com --allow you@example.com
<span class="cmt"># 1. tunnel CIDR route      10.0.0.5/32 → your tunnel</span>
<span class="cmt"># 2. infrastructure target  'winbox' = 10.0.0.5</span>
<span class="cmt"># 3. proxied DNS            rdp.example.com → &lt;tunnel-id&gt;.cfargotunnel.com</span>
<span class="cmt"># 4. Access app             browser rendering RDP + email allow-list</span></code></pre>
  <p>Users log in at the App Launcher (<code>https://&lt;team&gt;.cloudflareaccess.com</code>),
  click the target's tile, and authenticate with the Windows account's own credentials —
  Cloudflare stores none of them. Prerequisite on the Windows side: Remote Desktop
  enabled and reachable at the given IP/port from wherever <code>cloudflared</code> runs.</p>
  <p>Zero-Trust API surfaces evolve; if step 4 is ever rejected, run the same command with
  <code>--plan</code>, keep steps 1–3 (they are stable), and finish the Access application
  in the dashboard (Access controls → Applications → self-hosted → browser rendering:
  RDP) — the target from step 2 will be waiting in the picker.</p>

  <p><strong>VNC — the Linux-native GUI path — uses a different model.</strong> The API
  rejects target contexts for vnc applications (error 12130), so unlike RDP, browser VNC is
  <em>not</em> Access for Infrastructure. <code>cf remote vnc</code> instead writes a plain
  ingress route via <code>cft</code> (<code>vnc.example.com → vnc://IP:PORT</code>) and puts
  an Access app of type <code>vnc</code> on the domain — two objects, no tunnel route, no
  target. The server side determines <em>what you see</em>: to mirror the box's real desktop
  run <code>x11vnc -display :0</code> (port 5900); on a headless box run TigerVNC
  (<code>vncserver :1</code>, port 5901, <code>--port 5901</code>). <code>cfr vnc</code>
  prints both recipes. Always set a VNC password (the browser prompts for it) and firewall
  the port externally (<code>ufw deny 5900</code> — the tunnel egress is local, so
  cloudflared still reaches it). Linux desktop rendering works in practice but is not
  Cloudflare's officially documented path; test your distro/desktop combo once.</p>

  <h2 id="remote-perms">6.3 · Token, teardown &amp; hardening</h2>
  <p>The DNS-only token from §2.2 is not enough for <code>cfr</code>. In the token editor
  (My Profile → API Tokens), add three permission rows and set the <em>first</em> dropdown of
  each to <strong>Account</strong> — these groups do not appear under the Zone scope:
  <strong>Access: Apps and Policies — Edit</strong>; <strong>Zero Trust — Edit</strong>
  (this is the group that covers infrastructure Targets — there is no separate
  "Access: Targets" entry); and <strong>Cloudflare Tunnel — Edit</strong> (covers the tunnel
  and its CIDR routes). Include your account under Account Resources. Note: adding the
  Zero Trust edit group requires the token owner to be a Super Admin.
  <code>cf remote doctor</code> probes each permission and names the missing ones. Teardown mirrors the layers:
  <code>cf remote remove NAME [--ip IP]</code> deletes the Access apps, targets matched by
  name (or by IP with <code>--force</code>), and <code>cfr:</code>-tagged tunnel routes;
  <code>cft remove NAME</code> clears ssh/vnc ingress routes.</p>
  <p><strong>Conflicts and partial failures.</strong> Cloud objects have real uniqueness
  keys — notably, one IP + virtual network pair belongs to exactly one target, whatever
  its name. Every <code>cfr</code> resource step therefore checks by the true key and
  applies <code>--on-conflict</code>: <code>reuse</code> (default — adopt the existing
  object and continue; if a target with another name already owns the IP, the app simply
  references that target), <code>recreate</code> (delete and re-create — but cfr
  <em>refuses to delete anything it did not create</em>: routes and DNS records are
  recognized by their <code>cfr:NAME</code> comment, apps by the <code>cfr-</code> prefix,
  and targets can carry no tag so deleting one always needs <code>--force</code>),
  <code>abort</code>, or <code>ask</code> (interactive per conflict). If a run fails
  midway, cfr lists exactly which objects it already created and prints the one-line
  cleanup command, so nothing is silently orphaned.</p>
  <p>Hardening ladder, mildest first: shorten <code>--session</code>; add device-posture or
  MFA rules to the generated policy in the dashboard; restrict RDP clipboard/file transfer
  in the policy's connection context; and for SSH, graduate to Access for Infrastructure
  with short-lived certificates — Cloudflare's CA signs per-session certs so there are no
  long-lived keys to leak, and every SSH command can be logged. That last step is a
  server-side trust change, so it stays a documented manual step rather than a
  <code>cfr</code> default.</p>

</main>
</div>
<script>
/* theme toggle — starts dark to match the gen-system reference's identity,
   but the pre blocks now follow the theme rather than staying dark */
(function(){
  let theme='dark';
  const btn=document.getElementById('themebtn');
  function apply(){
    document.body.className = (theme==='light' ? 'light' : '');
    btn.textContent = theme==='light' ? '☾ Dark' : '☀ Light';
  }
  btn.onclick=()=>{theme=theme==='light'?'dark':'light';apply();};
  apply();
})();
</script>
</body>
</html>
