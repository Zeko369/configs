# Dotfiles

Cross-platform configuration files for zsh, vim, tmux, and various editors.

## Quick Start

**macOS:**

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Zeko369/configs/master/bootstrap.sh)"
```

**Arch / CachyOS:**

```bash
sudo pacman -S --noconfirm git && git clone --recurse-submodules https://github.com/Zeko369/configs.git ~/repos/configs && ~/repos/configs/install-arch.sh && ~/repos/configs/install.sh
```

**Debian / Ubuntu:**

```bash
sudo apt update && sudo apt install -y git curl && git clone --recurse-submodules https://github.com/Zeko369/configs.git ~/repos/configs && ~/repos/configs/install-debian.sh && ~/repos/configs/install.sh
```

## Structure

```
configs/
├── zshrc                    # Base zsh config (cross-platform)
├── tmux.conf                # Tmux config
├── ghostty_config           # Ghostty terminal
├── codex/
│   └── config.toml          # Codex settings → ~/.codex/config.toml
├── Brewfile                 # macOS packages
├── macos/
│   ├── file-associations.json  # Default apps by macOS content type
│   ├── file-associations-setup.json # Additional file defaults
│   ├── file-associations-setup.md   # One-time Codex setup with dialog handling
│   └── file-associations.swift # Native apply/check helper
├── bin/macos-file-associations # Apply or verify just the file associations
├── work-tailnet/            # Public submodule: 2nd tailnet CLI, macOS services, Raycast v2
├── valkey/
│   └── overrides.conf       # Repo-wide Valkey overrides (macOS)
├── postgres/
│   └── overrides.conf       # Repo-wide Postgres overrides (macOS)
│
├── install.d/               # Service setup fragments sourced by install.sh
│   ├── valkey.sh            # Wires Homebrew valkey.conf (macOS)
│   ├── postgres.sh          # Wires each installed postgresql@N (macOS)
│   └── mise-tool-update.sh  # Starts the mise updater (macOS/Linux, version checked)
│
├── vim/
│   ├── vimrc                # Modern vim config (no plugins needed)
│   ├── ideavimrc            # JetBrains IDE vim bindings
│   └── legacy-vimrc         # Old plugin-heavy config (reference)
│
├── vscode/                  # Cursor/VSCode settings
│   ├── settings.json
│   ├── keybindings.json
│   └── cursor-extensions.txt # Reproducible Cursor extensions
│
├── zed/                     # Zed editor settings
│   ├── settings.json
│   └── keymap.json
│
├── shell/                   # Extra shell utilities
│   ├── aliases              # Additional aliases
│   ├── functions.sh         # Package.json helpers
│   └── ls.sh                # Smart ls fallback
│
├── local/                   # GITIGNORED - machine-specific
│   ├── .zshrc               # → ~/.zshrc
│   ├── .vimrc               # → ~/.vimrc
│   ├── .tmux.conf           # → ~/.tmux.conf
│   ├── ghostty.local        # Loaded by ghostty_config
│   ├── valkey.conf          # Machine-specific Valkey overrides
│   ├── postgres.conf        # Machine-specific Postgres overrides
│   └── work-tailnet.json    # Private work-tailnet routes and Raycast shortcuts
│
└── local/example/           # Safe templates copied into local/
```

## Key Bindings (consistent across editors)

| Binding | Action |
|---------|--------|
| `jk` | Escape to normal mode |
| `B` / `E` | Start / End of line |
| `Cmd+T` | File finder |
| `Cmd+P` | Symbol search |
| `Space` | Leader key |

## Customization

### AI CLI shortcuts

| Command | Authentication |
|---------|----------------|
| `cx` | CPA Codex through `codex-cliproxy` |
| `cxd` | Native Codex login through `codex-direct` |
| `cc` | CPA Claude pool: personal + work, with sticky sessions |
| `ccw` | CPA Claude Work only through `claude-work` |
| `ccwd` | Native Claude Work login through `claude-work-direct` |
| `ccp` | CPA Claude Personal only through `claude-personal` |
| `codex` / `claude` | Regular subscription authentication |

`cx`, `cxd`, `cc`, `ccw`, `ccwd`, and `ccp` retain the existing permission-bypass flags. The CPA wrappers
must be provisioned separately on each host, with that host's private API key;
no keys belong in this repository. They select proxy authentication per process
with host-specific keys. Work/personal-only keys restrict the upstream account;
the personal profile uses `~/.claude-personal` and the pool keeps the normal home.
Plain Codex defaults to the
`openai` provider; plain Claude settings should have no CPA base URL or API key
helper. T3's CPA provider profiles use the wrappers directly.

After changing aliases, run `source ~/repos/configs/shell/functions/editors.sh`
or open a new shell.

The Neovim config requires **Neovim 0.11.3 or newer** (`nvim --version`). The
Debian/Ubuntu dev tier installs Neovim through mise to cover older apt packages.
For `--cli-bare`, use a newer Neovim package or install it through mise before
loading this config. Treesitter is pinned to its compatible `master` branch;
update the plugin and configuration together.

Edit files in `local/` for machine-specific settings:

```bash
# local/.zshrc
source "$CONFIGS_DIR/zshrc"
export SOME_API_KEY="xxx"
```

```vim
" local/.vimrc
source $HOME/repos/configs/vim/vimrc
colorscheme retrobox
```

## Setup

For transferring authenticated CLI settings from a Mac to a Linux host, see
[the credential transfer guide](docs/mac-credentials.md). The exporter inventories
names by default; `--send` streams selected credentials over SSH to the receiver.
Machine-local database services can be managed with `configs-services` when
`local/compose-services.yml` is configured.

There are two stages:

1. A platform-specific package installer (`Brewfile` on macOS, `install-debian.sh` on Debian/Ubuntu, `install-arch.sh` on Arch/CachyOS).
2. `./install.sh` to wire up symlinks. This is cross-platform and idempotent.

### macOS

```bash
./bootstrap.sh                                       # Xcode CLT + Homebrew
brew bundle install --file=~/repos/configs/Brewfile
./install.sh
mise trust ~/repos/configs
mise -C ~/repos/configs install                      # runtimes + developer CLIs
./macos-defaults.sh                                  # dock/trackpad/keyboard + postgres bootstrap
```

### macOS file associations

**On a new Mac**, after `brew bundle install`, ask Codex to run the
[one-time file association setup](macos/file-associations-setup.md). Codex can
click the macOS confirmation dialogs. The full setup adds JSON, JavaScript,
SVG, and other source files for Zed, MKV, MP4, and other media for IINA,
and RAR archives for Keka.

[`macos/file-associations.json`](macos/file-associations.json) contains the
baseline Zed defaults for Markdown, scripts, YAML/XML, and C/C++. The
[`--setup` profile](macos/file-associations-setup.json) adds the rest.

```bash
./bin/macos-file-associations --check          # check the baseline
./bin/macos-file-associations --check --setup  # check the full setup
./bin/macos-file-associations --apply --setup  # apply and verify the full setup
```

`macos-defaults.sh` applies the baseline. The helper uses the native macOS
API, validates the selected configuration up front, skips matching defaults,
and verifies temporary sample files in a fresh process.

macOS groups extensions by content type, so `.svg` and `.svgz`, for example,
share a default. Individual files can have their own “Open With” override.

### Helium app icons

The artwork in [`macos/icons`](macos/icons) is for the vendor Helium app in
`/Applications` and the separately installed Helium Work app. The helper looks
for Work in `/Applications` first, then `~/Applications`. It stores custom icons
in Finder metadata, outside the signed app resources. Updating or replacing an
app can discard its custom icon.

```bash
./bin/macos-helium-icons --apply    # apply the icons now
./bin/macos-helium-icons --check    # verify both installed icons
./bin/macos-helium-icons --install  # reapply automatically at login and after updates
```

The user LaunchAgent checks at login, when `~/Applications` changes, and every
minute. It skips absent apps and checks each bundle ID before writing.
If macOS blocks changes to the vendor
app, automatic repair requires App Management permission for the compiled
`~/Library/Application Support/configs/helium-icons/helium-icons` helper.
You can also [paste the PNG onto the icon in Finder’s Get Info window](https://support.apple.com/guide/mac-help/mchlp2313/mac).
See [Helium Work setup and updates](macos/helium-work.md) for the separate app,
Developer ID signing, Apple notarization, and 1Password integration.

### Linux — three tiers

Both Linux installers expose the same flags:

| Flag | What you get |
|------|--------------|
| `--cli-bare` | Server-grade shell only — zsh + prompt + history + tmux + nav, git basics |
| `--cli-dev` | Bare + language runtimes, cloud CLIs, media tools, Git extras |
| `--gui` (default) | Bare + dev + desktop apps |

```bash
./install-arch.sh             # full install
./install-arch.sh --cli-bare  # for SSH'd servers

./install-debian.sh           # full install
./install-debian.sh --cli-dev # dev box, no desktop apps

./install.sh                  # symlinks (always run after the package step)
```

If this checkout predates the work-tailnet submodule, initialize it once:

```bash
git submodule update --init -- work-tailnet
```

**Arch** uses `pacman` + `paru` (auto-bootstrapped if missing, skipped entirely on `--cli-bare`). AUR package names are best-effort; comment out anything that fails and report.

**Debian** GUI coverage is intentionally minimal — most casks need vendor PPAs / `.deb`s. All tiers install Starship, Atuin, and lazygit through mise; the dev tier adds the shared runtimes and the remaining tools in `debian-mise-tools.toml`. The installer preserves an existing Docker engine and uses PostgreSQL client libraries when a server already listens on port 5432. It configures the login shell and links dotfiles before installing runtimes, so a failed download or build can be retried without leaving shell setup incomplete.

`~/.zshrc` links to `local/zshrc`, which sources the shared `zshrc`. `~/.zshenv` links to `local/zshenv` and adds `~/.local/bin` and mise shims to PATH for non-interactive SSH commands. New logins use Zsh after installation; an existing terminal can switch with `exec zsh -l`. Headless clipboard copying uses OSC 52 and requires support in the local terminal; clipboard reading requires a desktop session.

Run `configs-doctor` to check shell setup, or `configs-doctor --dev` to check the full developer tool set and configured mise versions. Run it outside a project to inspect the global environment.

On Linux, Codex uses `local/codex.toml`: an existing config is preserved there, or `codex/config-linux.toml` is copied as a starting point. This avoids importing the Mac's app paths, notification executable, and machine-specific plugin marketplaces. On macOS, Codex continues to use `codex/config.toml`.

### Automatic CLI updates

With mise **2026.10.9 or newer**, the globally symlinked `mise.toml` opts Codex,
Claude Code, Grok Build, Antigravity CLI, OpenCode, and pi into update checks
every 6 hours, and BTCA, agent-browser, yt-dlp, ni, wakatime, and
claude-monitor every 24 hours. `./install.sh` sets up
the declared user service automatically on macOS and Linux after linking the
global config. If mise is missing or older than 2026.10.9, the installer skips
the service with a warning; upgrade mise and rerun `./install.sh`.

On Linux, the service requires a working systemd user manager. If the user
service manager is unavailable or setup fails, installation continues. To
apply the service again after resolving the problem:

```bash
mise bootstrap services apply --yes
```

The service checks hourly and upgrades each opted-in tool when its interval is
due, including when no shell is open. This keeps downloads out of command
launches. Check it with `mise bootstrap services status`. If the updater is
stopped, reapply the service. While it is stopped, mise falls back to checking
at shell prompts and shim/exec launches.

Updates respect the configured release-age delay and its existing agent CLI
exceptions. Project-pinned versions take precedence, and a failed update falls
back to the installed version. Run `mise doctor` to inspect update failures.
See [mise's automatic tool updates](https://mise.jdx.dev/dev-tools/#automatic-tool-updates).

Mise installs the vendor binaries for Claude Code, Grok Build, and Antigravity
CLI. The shared config disables their built-in updates. Grok follows xAI's
unified release feed and uses the `grok` command. Cursor's `agent` and
`cursor-agent` commands use the separate Cursor install.

After switching from a vendor installer, use `type -a claude grok agy` to
check which command wins. Remove the old Grok binary directory from shell
`PATH`, and back up any old launch links under `~/.local/bin` that precede
mise's shims. Claude wrappers that use `~/.local/bin/claude` can point that
path at the mise shim.

### Authenticating GitHub

After `brew bundle` (or the Linux equivalent) installs `gh`:

```bash
gh auth login          # pick SSH — generates an Ed25519 key and uploads it for you
git -C ~/repos/configs remote set-url origin git@github.com:Zeko369/configs.git
```

### Valkey (macOS)

`./install.sh` generates Homebrew's `etc/valkey.conf` as a wrapper that includes:

1. Homebrew's stock Valkey config
2. Repo-wide overrides from `valkey/overrides.conf`
3. Machine-specific overrides from `local/valkey.conf`

If Valkey is already running, reload it after config changes:

```bash
brew services restart valkey
```

### Postgres (macOS)

Same layering idea as Valkey, adapted to how Postgres stores config. Each
version's real `postgresql.conf` lives in its data dir and is generated by
`initdb`, so `./install.sh` doesn't replace it — it appends a managed include
block (between `configs-managed` markers) to every installed version's config:

1. The initdb base config (left untouched above the markers)
2. Repo-wide overrides from `postgres/overrides.conf` (e.g. `max_connections = 200`)
3. Machine-specific overrides from `local/postgres.conf`

PostgreSQL uses last-assignment-wins, so the includes override the defaults
above them. The block is rewritten idempotently on every `install.sh` run.

**One server, one version.** The Brewfile pins exactly one `postgresql@N`
(currently `@18`), linked into `$(brew --prefix)/bin`, serving every project and
worktree from a single cluster on 5432 — per-project databases are cheap, extra
servers are not. `macos-defaults.sh` discovers the installed version rather than
hardcoding it, so a major upgrade is a one-line Brewfile edit plus a
dump/restore. Note that local is intentionally ahead of production (DO managed
PostgreSQL 15); CI is the gate that must match prod, not this machine.

To run a second version side by side (reproducing a version-specific bug), do
*not* `brew link` back and forth — that is global mutable state that changes
under anything already running. Give it its own port instead, or use the
project's `docker-compose.deps.yml`, and select it with `PGPORT` or a full
connection string.

After config changes, restart any running instance to apply (some settings,
like `max_connections`, require a restart):

```bash
brew services restart postgresql@18
```

### Work tailnet (macOS)

[`work-tailnet`](https://github.com/Zeko369/work-tailnet) is a public submodule containing the
second userspace Tailscale daemon, PAC tooling, CLI, and Raycast extension. Private hostnames,
routes, and site shortcuts stay in the ignored `local/work-tailnet.json` file.

`./install.sh` initializes the submodule when needed, creates the private config template, and
installs `tswork`, `tswork-pac`, and `tswork-run` into `~/.local/bin`. After filling in the JSON:

```bash
./work-tailnet/macos/setup.sh
```

To import the extension into Raycast v2 Beta, keep v2 running and run:

```bash
cd work-tailnet/raycast
npm ci
npm run dev
```

The extension reads the same private JSON and shells out to the stable CLI link, so the submodule
can move or update without breaking it.

For Cursor/VSCode, sync settings and ensure the recorded Cursor extensions are installed:
```bash
./sync cursor
```
