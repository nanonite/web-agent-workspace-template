# Development Environment

You are running inside a Docker sbx sandbox (microVM). The host provides
network filtering via `sbx policy`. You have full sudo access inside this
VM but cannot reach the host filesystem outside the workspace.

The human uses VS Code on the host to view and edit files. Changes you make
to workspace files appear in their editor instantly. Changes they make in
VS Code appear here instantly — the workspace is a direct filesystem mount.

## VS Code Security (host-side)

The sandbox shares the workspace filesystem with the host. VS Code MUST
open this workspace in **restricted mode** (untrusted workspace) to prevent
auto-execution of tasks, scripts, and extension commands that could be
planted by a compromised sandbox.

**Host command:**
```
code --disable-workspace-trust /home/goya/escuela-brahmavidya-workspace
```

- Tasks, debug configs, and extension auto-runs are disabled in restricted mode
- LSP (TypeScript) and syntax highlighting still work
- VS Code prompts before running any workspace-defined commands

## Toolchain

- pnpm (via corepack)
- Node.js 22+
- Docker (private daemon inside this sandbox — not the host's)
- Git

## Primary dependency

`@elenajs/core` — Elena progressive web component library
(https://elenajs.com, installed from npm via verdaccio).

Import in components:
```js
import { Elena } from "@elenajs/core";
```

## open-design Skills (design reference)

The `open-design/` directory is a git submodule from
https://github.com/nexu-io/open-design (Apache-2.0). It provides:

- **63 Skills** (under `open-design/skills/`) — design skill definitions following
  the Claude Code `SKILL.md` convention, with `od:` frontmatter for
  platform, scenario, fidelity, preview type, etc.
- **139 Design Systems** (under `open-design/design-systems/`) — portable
  `DESIGN.md` files with color, typography, spacing, layout, components,
  motion, voice, brand, and anti-pattern tokens for well-known products
  (Linear, Stripe, Vercel, Airbnb, Tesla, Notion, etc.)

These are reference files only (no npm dependencies, no daemon).
When generating UI, you can `Read` relevant skill files and apply
design tokens from any design system. The submodule is version-pinned
by the human. Do not modify files inside `open-design/` — reference them
as read-only design assets.
```

## Environment Setup

Run these steps on first run or after a clean sandbox is created:

1. Verdaccio auto-starts on sandbox boot via `/etc/sandbox-persistent.sh`.
   If it's not running, start it manually:
   ```
   source ~/.bashrc && nohup verdaccio --config /home/goya/escuela-brahmavidya-workspace/verdaccio-config.yaml > /tmp/verdaccio.log 2>&1 &
   ```

2. Configure pnpm to use the local registry:
   ```
   pnpm config set registry http://localhost:4873
   ```

3. Install project dependencies (goes through verdaccio):
   ```
   pnpm install --frozen-lockfile
   ```

4. The environment is ready. Start the dev server or run tests as needed.

## Package Lock Protocol

The host enforces a network policy via `sbx policy`. npmjs.org
(registry.npmjs.org) is DENIED by default in the LOCKED state.
Verdaccio cannot fetch new packages from npmjs when locked.

WHEN YOU NEED A NEW NPM PACKAGE:

1. Report to the human clearly:
   "I need package `<name>@<version>` for `<reason>`."

2. WAIT for the human to unlock npmjs. They will inspect the package
   before approving. Do not proceed until they confirm.

3. After the human confirms unlock: run `pnpm add <name>`.
   This goes through verdaccio, which fetches and caches the package.

4. The human will re-lock npmjs after installation. Continue working.

DO NOT:
- Attempt to change npm registry config to bypass verdaccio
- Use curl, wget, or any other tool to download packages directly
  (blocked at the network layer regardless)
- Edit verdaccio config or docker-compose.yml without human instruction

## Starting the dev server

Start the project's dev server and bind to `0.0.0.0` so the host can
reach it via `sbx ports`:
```
<project-dev-command> --host 0.0.0.0
```

The human runs `sbx ports pwa-sandbox --publish 3000` to expose it to
their browser at `http://localhost:3000`.

## File modifications

- Changes to the workspace are live on the host filesystem.
- `node_modules/` is in the workspace and persisted across restarts.
- `.od/` and `.sbx/` directories should be gitignored.

## What you can do

- Run pnpm, node, git, docker compose, docker
- Install system packages with sudo apt-get
- Modify any file in the workspace
- Run tests, linters, build commands
- Create git commits and branches

## What is blocked (by host proxy)

- Direct access to npmjs.org when LOCKED
- Access to any domain not in the sbx policy allowlist
- Access to host filesystem outside the workspace
- Access to host Docker daemon or other host processes
