# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Project Satori — an AI-first terminal architecture connecting MacBooks to DGX Spark hosts via Mosh (persistent UDP) with AI agent notifications through cmux. The repo contains the specification, setup scripts, and Zellij layout needed for reproducible deployment.

## Architecture

Two sides connected by Mosh:

- **Host (MacBook):** `cmux` (Ghostty-based GUI with AI sidebar) + Mosh client
- **Remote (DGX Spark):** Zellij multiplexer + Mosh server
- **Glue:** OSC 777/99 escape sequences trigger cmux notification rings when Claude Code needs attention

## Repository Structure

- `.docs/specification.md` — Original architecture specification
- `layouts/satori.kdl` — Zellij layout deployed to DGX by setup-remote.sh
- `scripts/setup-local.sh` — MacBook: installs cmux + mosh, configures Ghostty
- `scripts/push-terminfo.sh` — MacBook: pushes xterm-ghostty terminfo to a DGX host
- `scripts/deploy-remote.sh` — MacBook: copies setup script + layout to DGX and runs it over SSH
- `scripts/setup-remote.sh` — DGX: installs mosh + zellij, deploys layout and notification helpers

## Setup Flow

1. `./scripts/setup-local.sh` on MacBook
2. `./scripts/push-terminfo.sh <DGX_HOST>` from MacBook
3. `./scripts/deploy-remote.sh <DGX_HOST>` from MacBook
4. Connect: `mosh <DGX_HOST> -- zellij --layout satori`

## Key Details

- All scripts are idempotent — safe to re-run without duplicating config entries
- `setup-remote.sh` auto-detects zsh vs bash for shell rc configuration
- The Satori layout source of truth is `layouts/satori.kdl`; `setup-remote.sh` copies it into `~/.config/zellij/layouts/`
- Notification helpers (`notify_cmux`, `claude-watch` alias) are guarded by a marker comment `# -- satori-notifications --` to prevent duplicate insertion
