# Project Satori — AI-Native Terminal Kit

A reproducible setup for an AI-first terminal environment connecting a **MacBook** to a **DGX Spark** via persistent, drop-proof connections with built-in AI agent notifications.

```
┌─────────────────────┐         UDP (Mosh)         ┌──────────────────────────┐
│  MacBook            │ ◄─────────────────────────► │  DGX Spark               │
│                     │                             │                          │
│  cmux (Ghostty GUI) │                             │  Zellij (multiplexer)    │
│  ├─ AI sidebar      │                             │  ├─ Claude Code pane     │
│  └─ Notification    │  ◄── OSC 777 sequences ──── │  ├─ GPU Monitor pane     │
│     rings           │                             │  └─ Project Logs pane    │
└─────────────────────┘                             └──────────────────────────┘
```

## Prerequisites

| Machine | Requirement |
|---------|-------------|
| MacBook | macOS, [Homebrew](https://brew.sh) |
| DGX Spark | Ubuntu/Debian with `apt`, `nvidia-smi`, SSH access |

## Quick Start

### 1. Local setup (MacBook)

```bash
./scripts/setup-local.sh
```

Installs `cmux` and `mosh`, then configures Ghostty for SSH terminfo injection.

### 2. Push terminfo to the DGX

```bash
./scripts/push-terminfo.sh <DGX_HOST>
```

Exports the `xterm-ghostty` terminfo so the DGX recognises your terminal. Run this once per DGX host.

### 3. Remote setup (DGX Spark)

From your MacBook, deploy and run the remote setup over SSH:

```bash
./scripts/deploy-remote.sh <DGX_HOST>
```

This copies the setup script and Zellij layout to the DGX, runs the install (mosh, zellij, notifications), and cleans up the temporary files.

### 4. Connect

```bash
mosh <DGX_HOST> -- zellij --layout satori
```

This opens the Satori workspace: Claude Code on the left, GPU monitor and logs on the right, with the tab bar and status bar framing the layout.

## What you get

- **Drop-proof sessions** — Mosh uses UDP; closing your laptop lid or losing Wi-Fi just dims the screen and resumes instantly.
- **AI notification rings** — When Claude Code exits or needs attention, `cmux`'s sidebar glows blue via OSC 777 escape sequences, even if you're in a different tab.
- **One-command workspace** — The `satori` Zellij layout launches Claude Code, `nvidia-smi`, and a log pane in a single split view.

## Repository Structure

```
.docs/specification.md   # Original architecture specification
layouts/satori.kdl       # Zellij layout file (deployed by setup-remote.sh)
scripts/
  setup-local.sh         # MacBook: install cmux + mosh, configure Ghostty
  push-terminfo.sh       # MacBook: push xterm-ghostty terminfo to DGX
  deploy-remote.sh       # MacBook: deploy and run remote setup over SSH
  setup-remote.sh        # DGX: install mosh + zellij, deploy layout + notifications
```

## Customisation

- **Zellij layout** — Edit `layouts/satori.kdl` to add panes, change split ratios, or swap commands.
- **Notifications** — The `notify_cmux` shell function in your rc file can be called from any script: `notify_cmux "Title" "Body"`.
- **Multiple DGX hosts** — Run `push-terminfo.sh` and `deploy-remote.sh` for each host.
