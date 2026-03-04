# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Satori Terminal Kit — AI-first development environment tooling born from building Proofpoint Satori. Connects MacBooks to DGX Spark hosts via Mosh (persistent UDP) with AI agent notifications through cmux. The repo contains the specification, setup scripts, and Zellij layouts needed for reproducible deployment.

## Architecture

Two sides connected by Mosh:

- **Host (MacBook):** `cmux` (Ghostty-based GUI with AI sidebar) + Mosh client
- **Remote (DGX Spark):** Zellij multiplexer + Mosh server
- **Glue:** OSC 777/99 escape sequences trigger cmux notification rings when Claude Code needs attention

## Repository Structure

- `.docs/specification.md` — Original architecture specification
- `layouts/satori.kdl` — Default Zellij workspace layout (Claude Code + GPU monitor + logs)
- `layouts/satori-research.kdl` — Research layout (Claude Code 60% + Reference + Notes)
- `layouts/satori-review.kdl` — Code review layout (Claude Code + Diff View + Tests + Logs)
- `scripts/setup-local.sh` — MacBook: installs cmux + mosh, configures Ghostty
- `scripts/push-terminfo.sh` — MacBook: pushes xterm-ghostty terminfo to a DGX host
- `scripts/deploy-remote.sh` — MacBook: copies setup scripts + all layouts to DGX and runs over SSH
- `scripts/setup-remote.sh` — DGX: installs mosh + zellij, deploys layouts and notification helpers

## Setup Flow

1. `./scripts/setup-local.sh` on MacBook
2. `./scripts/push-terminfo.sh <DGX_HOST>` from MacBook
3. `./scripts/deploy-remote.sh <DGX_HOST>` from MacBook
4. Connect: `mosh <DGX_HOST> -- zellij --layout satori`

## Key Details

- All scripts are idempotent — safe to re-run without duplicating config entries
- `setup-remote.sh` auto-detects zsh vs bash for shell rc configuration
- All `layouts/satori*.kdl` files are deployed by `setup-remote.sh` into `~/.config/zellij/layouts/`
- Three layouts available: `satori` (default), `satori-research` (discovery), `satori-review` (code review)
- Shell helpers (`notify_cmux`, `satori_status`, `claude-watch`) are guarded by a marker comment `# -- satori-notifications --` to prevent duplicate insertion
- `satori_status` updates pane titles with Unicode glyphs: ⟳ working, ◉ waiting, ✓ done, ✗ error
- `claude-watch` wraps `claude code` with automatic status indicators and exit notifications
