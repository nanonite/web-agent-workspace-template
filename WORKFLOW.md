# Dev Workflow — Escuela Brahmavidya

## Architecture

```
┌─────────────────────────────────────────────┐
│  Host (your machine)                         │
│                                               │
│  VS Code ── virtiofs mount ──► Workspace     │
│  sbx ports --publish 3001:3001 (port forward)  │
│  Brave (hardened) ──► localhost:3001         │
└──────────────────┬──────────────────────────┘
                   │ sandbox boundary
┌──────────────────▼──────────────────────────┐
│  pwa-sandbox (microVM)                       │
│                                               │
│  pnpm dev ──► Next.js 16 dev server          │
│               ▼ http://0.0.0.0:3001          │
│  open-design/skills/ (reference files)       │
│  open-design/design-systems/ (tokens)         │
│  verdaccio (local npm cache on :4873)        │
└─────────────────────────────────────────────┘
```

## 1. Start the sandbox and dev environment

### Step 1: Start the sandbox (host)

The sandbox must be running before you can exec into it or publish ports.

```bash
sbx run pwa-sandbox
```

This boots the microVM and keeps it alive. Use `sbx exec` for one-off
commands; use `sbx run` when you need the sandbox to stay up for port
publishing.

**Other sandbox commands:**

```bash
sbx stop pwa-sandbox    # pause (VM state preserved)
sbx rm pwa-sandbox      # destroy (workspace files on host untouched)
sbx reset               # destroy everything including cached images
```

### Step 2: Start the dev server (inside sandbox)

```bash
pnpm dev
```

The `--hostname 0.0.0.0` is baked into `package.json` — no flags needed.
Next.js hot-reloads at `http://0.0.0.0:3001`.

### Step 3: Publish the port (host)

```bash
sbx ports pwa-sandbox --publish 3001:3001
```

The syntax is `HOST_PORT:SANDBOX_PORT`. Without the host port prefix,
`sbx` allocates a random ephemeral port (e.g. `32768`). Always specify
the host port explicitly.

Check forwarded ports at any time:
```bash
sbx ports pwa-sandbox
```
or
```bash
sbx list
```

**Troubleshooting:** If `sbx list` shows stale or duplicate port mappings
(e.g. from previous `--publish` runs or sandbox restarts), unpublish
them before publishing fresh:

```bash
sbx ports pwa-sandbox --unpublish <host-port>:<sandbox-port>
sbx ports pwa-sandbox --publish 3001:3001
```

## 2. Hardened browser (Brave)

Brave provides built-in adblock, fingerprinting protection, and tracker
blocking — all without extensions.

### One-time settings setup

Open `brave://settings` and configure:

**Shields** (`brave://settings/shields`):
- Tracker & ad blocking: **Aggressive**
- Upgrade connections to HTTPS: **Enabled**
- Block fingerprinting: **Strict**
- Block cookies: **All cookies** (or "Cross-site" if you use cookies in dev)

**Privacy** (`brave://settings/privacy`):
- WebRTC IP handling: **Disable non-proxied UDP**
- Use Google services for push messaging: **Off**
- Allow privacy-preserving product analytics: **Off**
- Auto-send diagnostic reports: **Off**

**System** (`brave://settings/system`):
- Continue running background apps when Brave is closed: **Off**

### Launch command

```bash
brave-browser \
  --user-data-dir=/tmp/brave-dev \
  --no-first-run \
  --no-default-browser-check \
  --disable-extensions \
  --disable-background-networking \
  --disable-component-update \
  --disable-sync \
  http://localhost:3001 &
```

The `--user-data-dir=/tmp/brave-dev` flag gives you an isolated, ephemeral
profile — no cookies, history, extensions, or site data carry over from
your main Brave instance. The temp directory is discarded on reboot.

Close the window when done.

## 3. Development cycle

### open-design skills (design reference)

Skills are **read-only design assets** under `open-design/skills/`. They
define UI patterns, not code. Read them when:

| Trigger | Skill to read |
|---|---|
| Building a landing page | `open-design/skills/saas-landing/SKILL.md` |
| Designing a pricing page | `open-design/skills/pricing-page/SKILL.md` |
| Creating a dashboard | `open-design/skills/dashboard/SKILL.md` |
| Mobile-first view | `open-design/skills/mobile-app/SKILL.md` |
| Adding animations | `open-design/skills/motion-frames/SKILL.md` |
| Brutalist / editorial / soft styles | `web-prototype-taste-*` skills |
| Any visual design task | `open-design/skills/critique/SKILL.md` |

### design-systems (token reference)

`open-design/design-systems/` contains `DESIGN.md` files for 139 products
(Linear, Stripe, Vercel, Airbnb, etc.). Use these for:

- Color palettes and typography scales
- Spacing and layout tokens
- Component patterns
- Voice and tone guidelines

### Elena web components

Elena renders Web Components via the mixin pattern. Import in pages:

```js
import { Elena, html } from "@elenajs/core";
```

See `pages/index.js` for a working example.

### Next.js

All standard Next.js patterns apply:
- `pages/` directory for routing
- `pnpm dev` for hot-reload
- `pnpm build` + `pnpm start` for production

_Production mode: `pnpm start -- --hostname 0.0.0.0` before publishing._

## 4. Installing new packages

The sandbox has **no internet access** to npmjs.org by default.

1. Tell the agent which package you need
2. Agent requests unlock from you
3. You unlock npmjs: `./unlock-npmjs.sh`
4. Agent installs via `pnpm add <pkg>` (goes through verdaccio)
5. You re-lock npmjs: `./lock-npmjs.sh`

## 5. Security notes

- The dev server only listens on `0.0.0.0` inside the sandbox — it is
  never directly reachable from your network
- `sbx ports` creates a per-process forward, not a global port open
- The Brave temp profile has no extensions, no saved logins,
  no connection to your sync accounts, and is discarded on reboot
- open-design skills contain no executable code — pure markdown
- Verdaccio is local-only, bound to `127.0.0.1:4873`
