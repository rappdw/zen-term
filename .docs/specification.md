This is a high-performance, "AI-First" terminal architecture. It is designed to solve the two biggest pain points in your current workflow: the fragility of SSH connections to the **DGX Spark** and the "tab-fatigue" of running multiple **Claude Code** agents.

---

## 1. System Components

* **Host (MacBook):** **cmux** (Ghostty-based GUI) + **Mosh** (Client).
* **Remote (DGX Spark):** **Zellij** (Multiplexer) + **Mosh** (Server).
* **The Glue:** **OSC 777/99 sequences** (for AI notification rings).

---

## 2. Phase 1: Local MacBook Setup

Install the foundation. Since `cmux` uses `libghostty`, it will read your existing Ghostty configs if you have them, but it adds the native macOS sidebar and AI notification logic.

```bash
# Install cmux (Ghostty-based with AI sidebar)
brew tap manaflow-ai/cmux
brew install --cask cmux

# Install Mosh for persistent UDP connections
brew install mosh

```

### Critical `~/.config/ghostty/config`

Ghostty needs to "tell" the DGX what it is. Add these lines to ensure smooth handshakes:

```text
# Enable terminfo and env injection for Mosh/SSH
shell-integration-features = sudo,ssh-terminfo,ssh-env
# Set the terminal type
terminfo-graphical = true

```

---

## 3. Phase 2: DGX Spark Setup

The DGX needs to be able to host the "persistent workspace" that survives your MacBook being closed.

```bash
# SSH into DGX normally one last time to install
sudo apt update
sudo apt install mosh zellij -y

# Inject Ghostty terminfo from your Mac to the DGX
# Run this from your MACBOOK terminal:
infocmp -x xterm-ghostty | ssh <your_dgx_ip> -- tic -x -

```

---

## 4. Phase 3: The "Satori" Workspace (Zellij Layout)

Create a specific layout file on your **DGX** at `~/.config/zellij/layouts/satori.kdl`. This layout allows you to see Claude Code, your GPU stats, and your logs simultaneously.

```kdl
layout {
    pane size=1 borderless=true {
        plugin location="zellij:tab-bar"
    }
    pane split_direction="vertical" {
        pane name="Claude Code" command="claude" {
            args "code"
        }
        pane split_direction="horizontal" {
            pane name="GPU Monitor" command="nvidia-smi" {
                args "-l" "1"
            }
            pane name="Project Logs"
        }
    }
    pane size=2 borderless=true {
        plugin location="zellij:status-bar"
    }
}

```

---

## 5. Phase 4: Enabling AI Notification Rings

To make `cmux` glow blue when Claude Code is waiting on the DGX, you need to hook into the terminal's notification sequence.

### Add to `~/.zshrc` (or `.bashrc`) on the DGX:

```bash
# Function to trigger cmux notification rings
notify_cmux() {
  # OSC 777 sequence: \e]777;notify;TITLE;BODY\a
  printf "\e]777;notify;%s;%s\a" "$1" "$2"
}

# Example: Wrap Claude Code to notify on exit/pause
alias claude-watch='claude code; notify_cmux "Claude Code" "Agent needs attention on DGX"'

```

---

## 6. How to Use Your New System

Once configured, your daily "Project Satori" workflow becomes a single command:

1. **Open cmux** on your MacBook.
2. **Connect via Mosh:** `mosh <your_dgx_ip> -- zellij --layout satori`
3. **The Result:** * If you lose Wi-Fi in Highland, UT, the screen just "dims" and instantly recovers when you're back online.
* If Claude Code hits a breakpoint, the **cmux sidebar** on your Mac will glow blue, even if you are in a different tab.
* You have a native macOS vertical sidebar to manage your local Mac Claude sessions and your DGX sessions side-by-side.


