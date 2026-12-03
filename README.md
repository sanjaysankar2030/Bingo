# Bingo

Bingo is a Java/TamboUI rewrite of the model switcher. It keeps the Pi, Codex,
Antigravity (`agy`), and OpenCode model discovery and launch paths, plus model
caching, psmux/tmux tabs, duplicate-window selection, and prefix+key/F8 binding
installation. The interactive selector is implemented in TamboUI, with live
fuzzy filtering and keyboard/mouse navigation without an external picker process.

## Run

From this directory:

```shell
mvn compile exec:java
```

That starts the default flow: pick a model inside psmux/tmux, or bootstrap and
attach to the `bingo` session when run outside a multiplexer. Commands can
be supplied to the application through Maven:

```shell
mvn compile exec:java -Dexec.args="help"
mvn compile exec:java -Dexec.args="install"
mvn compile exec:java -Dexec.args="models"
mvn compile exec:java -Dexec.args="pick --dir ."
```

After upgrading from the former `ocmodel` launcher, run the `install` command
once to replace its old psmux key binding with Bingo's current Maven launcher.

Use `--session`, `--key`, `--dir`, `--pi`, `--codex`, `--agy`, `--opencode`,
`--psmux`, `--namespace`, and `--maven` to override defaults. Environment overrides are
`BINGO_PI`, `BINGO_CODEX`, `BINGO_AGY`, `BINGO_OPENCODE`,
`BINGO_SESSION`, `BINGO_KEY`, `BINGO_PSMUX`, `BINGO_NAMESPACE`, and
`BINGO_MAVEN`.

The picker opens its TamboUI loading view before model discovery starts. On a
cache miss, agent CLIs are queried concurrently and each provider's models
appear as soon as that provider responds, so you can select without waiting for
the slowest CLI. Partial results are cached for reuse and refreshed in the
background. The cache is per user, CLI configuration, and working directory;
complete results are fresh for two minutes.

Bingo launches Pi in fullscreen TUI mode so the mouse wheel scrolls the chat
transcript inside Pi. Pi's regular mode uses terminal scrollback instead.

The picker captures the mouse: use the wheel to move through models and click a
row to select it. Mouse-wheel events are consumed across the whole picker so
psmux does not enter copy mode outside the model list.

Inside the Bingo picker, click a model to highlight it, then press Enter to
launch it. Scroll up or down anywhere in the picker to move through the choices.
Press Ctrl+Y to toggle approval bypass for future launches. The setting is
saved in `~/.bingo.properties` and starts off. When enabled, Bingo passes each
supported agent's bypass option (Codex and AGY); OpenCode uses `--auto`. Pi
already runs without interactive approval prompts and needs no extra flag.

TamboUI currently publishes snapshot releases, so the Maven project uses its
official Central Portal snapshot repository and pins the documented
`0.8.0-SNAPSHOT` BOM.

## Windows installer

The Windows installer bundles Bingo's Java runtime and TamboUI dependencies.
The target computer does not need Java, a JDK, or Maven. The installer is per
user and offers optional Pi, Codex, Antigravity, and OpenCode CLI components.
It installs psmux by default through WinGet, then adds Bingo's local psmux
plugin and key bindings. Codex, Antigravity, and OpenCode are optional WinGet
components; Pi uses its official installer. If a component install fails,
Bingo remains installed and the failure is logged to
`%LOCALAPPDATA%\Bingo\installer-tools.log`. WinGet is needed to install psmux
and the WinGet-managed components. After installing a CLI while psmux is
already running, restart psmux if the new CLI is not found in its PATH.

To build the Windows setup executable, use a Windows build machine with JDK 21
or newer, Maven, and Inno Setup installed. WinGet is used on the target machine
to install psmux and the selected WinGet components:

```powershell
./scripts/package-windows.ps1
```

The output is `target/windows-package/installer/Bingo-Setup-1.0.0.exe` for the
current project version. The installer leaves psmux and any selected agent
CLIs installed when Bingo is uninstalled; it removes Bingo's psmux integration.
