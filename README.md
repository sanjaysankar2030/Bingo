<div align="center">

<h1>🎯 Bingo</h1>

**A fast, keyboard- and mouse-driven TUI model switcher for coding agent CLIs inside `psmux` and `tmux`.**

Switch between **Pi**, **OpenAI Codex**, **Google Antigravity (`agy`)**, and **OpenCode** models from a single fuzzy-searchable terminal picker — opening each model in its own dedicated multiplexer tab or jumping straight back to an existing one.

![Java 21+](https://img.shields.io/badge/Java-21%2B-orange?logo=openjdk&logoColor=white)
![TamboUI](https://img.shields.io/badge/TUI-TamboUI_0.8.0--SNAPSHOT-00bcd4)
![Multiplexer](https://img.shields.io/badge/Multiplexer-psmux%20%7C%20tmux-4caf50)
![Platforms](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS-blue)

[Features](#features) · [Supported Agents](#supported-agents) · [Installation](#installation) · [Usage & Controls](#usage--controls) · [Configuration](#configuration) · [How It Works](#how-it-works)

</div>

---

```text
Bingo  •  Model switcher  •  Bypass approvals: OFF

Search: codex_

┌Available models──────────────────────────────────────────────────────────────┐
│ ▶ [Codex] gpt-5.1-codex                                                      │
│   [Codex] gpt-5.1-codex-mini                                                 │
│   [AGY] gemini-2.5-pro                                                       │
│   [Pi] openrouter/deepseek/deepseek-r1:free                                  │
│   [OpenCode] opencode/big-pickle                                             │
└──────────────────────────────────────────────────────────────────────────────┘
↑/↓ move  •  Enter launch  •  Ctrl+Y toggle bypass  •  Esc cancel
```

## Features

- **Unified multi-agent picker** — Discover and launch models across **Pi**, **Codex**, **Antigravity (`agy`)**, and **OpenCode** from one place.
- **Native Java TUI (`TamboUI`)** — Built-in interactive interface with live fuzzy search, animated startup splash, and zero external picker dependencies (`fzf` not required).
- **Full mouse & keyboard support** — Click rows to highlight, scroll the wheel anywhere in the picker without triggering `psmux` copy mode, or navigate with arrows and `PageUp`/`PageDown`.
- **Concurrent discovery & smart caching** — Queries all agent CLIs in parallel, streams results as providers respond, and serves a cross-directory stale-while-revalidate cache (30 min fresh, 24 hr background refresh).
- **Tab deduplication** — Selecting a model that already has a `bingo-<agent>-<model>` tab in your current `psmux`/`tmux` session jumps straight to that tab instead of opening duplicates.
- **Working-directory aware** — New model tabs automatically inherit the active pane's working directory (`#{pane_current_path}`).
- **One-command hotkey setup** — Binds `prefix + m` and `F8` (usable even inside full-screen agent TUIs) across `psmux` and `tmux`.
- **Persistent approval-bypass toggle** — Press `Ctrl+Y` in the picker to toggle auto-approve launch flags, saved to `~/.bingo.properties`.
- **Self-contained Windows installer** — Bundles Java 21 and all dependencies via `jpackage` + Inno Setup, with optional WinGet/official CLI setup.

---

## Supported Agents

| Agent | CLI | Model Discovery | Model Filter | Launch Command | Bypass Flag (`Ctrl+Y`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Pi** | `pi` | `pi --list-models` | Selectors ending in `:free` | `pi --tui-mode fullscreen --model <model>` | *Not needed* (runs without interactive prompts) |
| **Codex** | `codex` | `codex debug models` | Parses `"slug"` entries | `codex --model <model>` | `--dangerously-bypass-approvals-and-sandbox` |
| **Antigravity** | `agy` | `agy models` | All listed model IDs | `agy --model <model>` | `--dangerously-skip-permissions` |
| **OpenCode** | `opencode` | `opencode models` | `opencode/big-pickle`, `opencode/*-free`, and `:free` variants | `opencode mini --model <model>` | `--auto` |

> **Note:** Bingo launches Pi in `--tui-mode fullscreen` and enables `mouse on` in `psmux`/`tmux` so mouse-wheel scrolling navigates Pi's chat transcript instead of terminal scrollback.

---

## Installation

### Option 1: Windows Installer (Recommended on Windows)

The Windows setup executable (`Bingo-Setup-1.0.0.exe`) bundles a Java 21 runtime and all TamboUI dependencies — **no JDK or Maven installation is required** on the target machine.

1. Download and run `Bingo-Setup-1.0.0.exe` (per-user install into `%LOCALAPPDATA%\Programs\Bingo`, no admin required).
2. Choose your optional agent components:
   - **`psmux`** (`marlocarlo.psmux` via WinGet — required/selected by default)
   - **Pi** (installed via `https://pi.dev/install.ps1`)
   - **OpenAI Codex CLI** (`OpenAI.Codex` via WinGet)
   - **Google Antigravity CLI** (`Google.AntigravityCLI` via WinGet)
   - **OpenCode CLI** (`Anomaly.OpenCode` via WinGet)
3. The installer skips any CLI already available on `PATH` or installed via WinGet, automatically runs `Bingo.exe install`, and logs component install details to `%LOCALAPPDATA%\Bingo\installer-tools.log`.

> **Tip:** If you install a new agent CLI while `psmux` is already running, restart `psmux` so its environment picks up the updated `PATH`. Uninstalling Bingo cleanly removes Bingo's `psmux` integration while keeping `psmux` and your agent CLIs intact.

### Option 2: Run from Source (Windows, Linux, macOS)

#### Prerequisites

- **Java 21+**
- **Apache Maven**
- **`psmux`** (Windows) or **`tmux`** (Linux / macOS)
- At least one supported coding agent CLI (`pi`, `codex`, `agy`, or `opencode`)

#### Setup

From the repository root:

```bash
# 1. Install psmux / tmux key bindings (prefix+m and F8)
mvn compile exec:java -Dexec.args="install"

# 2. Launch Bingo (attaches to or creates the "bingo" session if outside a multiplexer)
mvn compile exec:java
```

> **Upgrading from `ocmodel`?** Running `install` once automatically replaces any legacy `# >>> ocmodel >>>` config block with Bingo's current binding.

> **Snapshot dependency note:** Because TamboUI currently publishes snapshot builds, [`pom.xml`](pom.xml) configures the Sonatype Central Portal snapshot repository and pins `dev.tamboui:tamboui-bom` to `0.8.0-SNAPSHOT`.

---

## Usage & Controls

### Multiplexer Hotkeys

After running `install`, you can open the Bingo model switcher from any `psmux` or `tmux` pane:

| Shortcut | Action |
| :--- | :--- |
| `prefix + m` | Open Bingo in a new window using the active pane's directory (key customizable via `--key` / `BINGO_KEY`) |
| `F8` | Open Bingo directly without pressing the prefix key (ideal inside full-screen agent TUIs) |

### Picker Controls

| Input | Action |
| :--- | :--- |
| **Type characters** | Fuzzy-filter models (prioritizes consecutive matches and `/`, `-`, space word boundaries) |
| `Backspace` | Delete the last search character |
| `↑` / `↓` | Move selection up or down |
| `PageUp` / `PageDown` | Jump 10 rows up or down |
| **Mouse wheel** | Scroll 3 rows up or down anywhere in the picker |
| **Left click** | Highlight a model row |
| `Enter` | Launch the highlighted model in a new tab (or switch to its existing tab) |
| `Ctrl+Y` | Toggle approval bypass (`ON` / `OFF`, persisted in `~/.bingo.properties`) |
| `Esc` / `Ctrl+C` | Cancel and close the picker |

### CLI Commands

```bash
mvn compile exec:java -Dexec.args="<command> [flags]"
```

| Command | Description |
| :--- | :--- |
| `bootstrap` *(default)* | Run `pick` if already inside `psmux`/`tmux`; otherwise create/reuse the `bingo` session and attach |
| `pick` | Open the interactive TUI model picker directly |
| `open` | Open a new `bingo` window running `pick` in the current pane's directory |
| `models` | Print all discovered `[Agent] model` entries to stdout |
| `cache-refresh` | Force a synchronous refresh of the model catalog cache |
| `install` | Install `psmux`/`tmux` key bindings (and Windows `psmux` plugin config) and reload live |
| `uninstall` | Unbind hotkeys and remove Bingo's `psmux`/`tmux` integration |
| `help`, `-h`, `--help` | Print CLI usage summary |

---

## Configuration

All defaults can be overridden with CLI flags or environment variables:

| CLI Flag | Environment Variable | Default | Description |
| :--- | :--- | :--- | :--- |
| `--session`, `-s` | `BINGO_SESSION` | `bingo` | Target `psmux`/`tmux` session name for `bootstrap` |
| `--key`, `-k` | `BINGO_KEY` | `m` | Key bound to `prefix + <key>` by `install` |
| `--dir`, `-d` | — | Active pane path / cwd | Working directory for model discovery and launched tabs |
| `--psmux` | `BINGO_PSMUX` | `psmux` (Win) / `tmux` (Unix) | Multiplexer executable name or path |
| `--namespace`, `-L` | `BINGO_NAMESPACE` *(fallback: `PSMUX_NAMESPACE`)* | *(empty)* | `psmux`/`tmux` socket namespace (`-L`) |
| `--pi` | `BINGO_PI` | `pi` | Path or command for the Pi CLI |
| `--codex` | `BINGO_CODEX` | `codex` | Path or command for the Codex CLI |
| `--agy` | `BINGO_AGY` | `agy` | Path or command for the Antigravity CLI |
| `--opencode` | `BINGO_OPENCODE` | `opencode` | Path or command for the OpenCode CLI |
| `--maven` | `BINGO_MAVEN` | `mvn.cmd` (Win) / `mvn` (Unix) | Maven executable used in source-mode bindings |
| `--ephemeral` | — | `false` | Internal flag used when opening picker windows |

---

## How It Works

### Model Discovery & Stale-While-Revalidate Cache

- **Parallel querying:** On a cache miss, Bingo runs all four CLI discovery commands concurrently (up to 45s per CLI) and pushes partial lists into the TamboUI view as soon as each provider answers.
- **Shared cross-project cache:** Catalogs depend on your configured CLI binaries (`pi`, `codex`, `agy`, `opencode`), not the current folder. Bingo hashes those executable settings with SHA-256 and shares one cache across all repositories:
  - **Windows:** `%LOCALAPPDATA%\bingo\<hash>.cache`
  - **Linux / macOS:** `${XDG_CACHE_HOME:-~/.cache}/bingo/<hash>.cache`
- **Freshness policy:** Complete caches are served immediately for **30 minutes**. Between **30 minutes and 24 hours**, Bingo serves the cached list instantly while refreshing in the background.

### Multiplexer & Settings Files

- **Picker preferences:** `~/.bingo.properties` stores `bypassApprovals=true|false` (off by default).
- **Windows (`psmux`):** `install` writes `~/.psmux/plugins/bingo/plugin.conf` (or `%XDG_CONFIG_HOME%\psmux\plugins\bingo\plugin.conf` if `XDG_CONFIG_HOME` is set) and adds a managed `# >>> bingo >>>` block (`set -g @plugin 'bingo'`) to `%PSMUX_CONFIG%` or the first existing file among `~/.psmux.conf`, `~/.psmuxrc`, `~/.tmux.conf`, and `~/.config/psmux/psmux.conf` (creating `~/.psmux.conf` if none exist).
- **Linux / macOS (`tmux`):** `install` adds a managed `# >>> bingo >>>` block directly to `$PSMUX_CONFIG`, `~/.tmux.conf`, or `~/.config/tmux/tmux.conf`.
- **Session options enabled:** `renumber-windows on`, `extended-keys on`, and `mouse on`.

---

## Building the Windows Installer

To build `Bingo-Setup-1.0.0.exe` on a Windows x64 machine:

### Build Prerequisites

- **JDK 21+** (with `jpackage`)
- **Maven**
- **Inno Setup** (`iscc`)

### Package Command

```powershell
./scripts/package-windows.ps1
```

Outputs:
- **Installer:** `target/windows-package/installer/Bingo-Setup-1.0.0.exe`
- **App image:** `target/windows-package/image/Bingo`

Useful script parameters:
- `-SkipInstaller` — build only the `jpackage` application image without running Inno Setup
- `-Maven <path>` — specify a custom Maven executable
- `-InnoCompiler <path>` — specify a custom `iscc` executable

---

## Project Structure

```text
bingo/
├── pom.xml                             # Maven build & TamboUI 0.8.0-SNAPSHOT dependencies
├── installer/
│   └── Bingo.iss                       # Inno Setup Windows installer script
├── scripts/
│   ├── package-windows.ps1             # Builds jpackage app image & Inno Setup installer
│   └── install-tool.ps1                # Installs psmux and optional agent CLIs via WinGet / Pi
└── src/main/java/dev/bingo/
    ├── Main.java                       # CLI entry point, subcommands, and tab launch logic
    ├── TuiPicker.java                  # TamboUI splash, fuzzy filter, mouse & keyboard UI
    ├── ModelService.java               # Concurrent CLI discovery & stale-while-revalidate cache
    ├── BindingInstaller.java           # psmux/tmux plugin & key-binding installer/uninstaller
    ├── Psmux.java                      # psmux/tmux process wrapper & window lookup
    ├── Config.java                     # CLI flag & environment variable resolution
    ├── PickerSettings.java             # Persistent ~/.bingo.properties preferences
    ├── Agent.java                      # Supported coding agent enum
    └── ModelChoice.java                # Agent + model record
```

---

## Contributing

Contributions, bug reports, and feature ideas are welcome!

1. Fork the repository and create a feature branch.
2. Verify the project compiles cleanly with Java 21+ and Maven:
   ```bash
   mvn compile
   ```
3. Open a pull request describing your change and how you tested it.

---

## License

*A `LICENSE` file has not been added yet — choose and add an open-source license (such as MIT or Apache-2.0) before publishing this repository.*

