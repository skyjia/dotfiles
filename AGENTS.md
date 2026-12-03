# AGENTS.md

Guidance for any AI agent working in this repository. This is the single source of
truth; `CLAUDE.md` only imports this file, so edit here.

## Repository Type

Personal dotfiles for macOS using GNU `stow` for symlink management. Not a
build-and-test codebase — focus on file operations, configuration edits, and task
automation.

The human-facing cookbook for everyday add/remove/upgrade/clean operations across
Homebrew, Python, npm, gems, cargo and embedded toolchains lives in
`README.md → Daily Maintenance`. This file is the agent-facing rule set and deliberately
overlaps it; keep both in sync when a maintenance rule changes.

## Key Commands

**Never use plain bash/sh.** The justfile is configured to use `fish` shell.

```bash
just all                     # Update everything (dotfiles, brew, shells, apps, editors, dev, AI)

just update-dotfiles         # Pull latest and update git submodules
just update-brew             # brew bundle --global, then upgrade, then cleanup
just update-shells           # fisher update (fish plugins)
just update-apps             # mas outdated (App Store apps)
just update-editors          # nvim (AstroUpdate + MasonUpdate), vscode, yazi
just update-dev              # R packages, asdf plugins, rust toolchain
just update-ai               # dws, bailian, claude, codebuddy, skillshare, grok, praisonai, hermes, pi CLI tools

just audit-embedded          # ESP toolchain status, read-only (eim + pio official commands)
just prune-embedded          # Same report + prints the eim/pio commands to run by hand
just brew-dump               # Regenerate brew/.Brewfile from current installs
just cargo-install-crates    # Install all cargo packages from crates.txt (new machine)
just cargo-install <pkg>     # Install one cargo package and sync to crates.txt
just npm-sync-defaults       # Install missing ~/.default-npm-packages into the active asdf Node

just wash-macos-provenance   # Clear quarantine/provenance xattrs from downloads
```

See `justfile` for the full task list.

### Editor Updates

```bash
nvim --headless "+AstroUpdate" "+MasonToolsUpdateSync" "+qa!"   # AstroNvim + Mason
just update-yazi                                                  # yazi plugins
```

## Stow Packages

Top-level directories are stowable packages applied via `stow package_name`. All
symlinks target `$HOME` (configured in `.stowrc`).

```bash
cd ~/dotfiles && stow zsh        # also: fish, nushell, git, karabiner, yazi, bat
```

| Package | Contents |
|---|---|
| `shell/` | POSIX-compatible shared environment (sourced by bash and zsh) |
| `scripts/` | Utility scripts stowed to `~/.local/scripts` (added to PATH) |
| `bash/` | Bash configuration (login, interactive, non-interactive sessions) |
| `git/` | Global git configuration and aliases |
| `zsh/` | Zsh configuration (sources shared env from `shell/`) |
| `fish/` | Fish shell configuration, `conf.d/` snippets, utility functions |
| `nushell/` | Nushell with autoloaded modules and `nu_scripts` submodule |
| `astro-nvim/` | AstroNvim configuration for Neovim |
| `zed/` | Zed editor settings |
| `raycast/` | Raycast script commands (via submodules) |
| `warp/` | Warp terminal settings and themes (via submodule) |
| `ghostty/` | Ghostty terminal configuration |
| `zellij/` | Zellij terminal multiplexer configuration |
| `cmux/` | cmux configuration |
| `karabiner/` | Karabiner-Elements configuration |
| `yazi/` | Yazi file manager with plugins and themes |
| `bat/` | Bat (cat clone) configuration |
| `starship/` | Starship prompt configuration |
| `brew/` | Homebrew manifest (`brew/.Brewfile`, applied globally) |
| `asdf/` | asdf version manager configuration and pinned versions |
| `R/` | R package configuration |
| `rust/` | Rust/cargo configuration incl. `crates.txt` manifest |
| `go/` | Go env file (`GOPROXY` mirror) — stowed to `~/Library/Application Support/go/env` |
| `uv/` | uv configuration (`uv.toml`) — Python interpreter policy |
| `aria2/` | aria2 download manager configuration |
| `npm/` | npm configuration |
| `odbc/` | ODBC database configuration (DuckDB driver DSN) |
| `wget/` | wget configuration |
| `ruby/` | Ruby configuration |

### Scripts Package

The `scripts/` package contains utility scripts (fish, bash, zsh) that are stowed to
`~/.local/scripts` (not `$HOME`). This directory is added to `$PATH` by both
`shell/.config/shell/env.sh` (bash/zsh) and `fish/.config/fish/conf.d/03-user-local-paths.fish`.

Scripts are organized flat in `scripts/` (no subdirectories) and linked directly to
`~/.local/scripts/`. Use clear, descriptive names. Example:

```bash
# Add a new script
echo '#!/usr/bin/env fish\necho "Hello"' > scripts/my-script
chmod +x scripts/my-script
stow -t ~/.local/scripts scripts

# Now callable from anywhere
my-script
```

Non-stowable working directory:
- `logs/` — debug log output (not a stow package)

## Git Submodules

Submodules must be updated together; `just update-dotfiles` or `just all` does this:

- `raycast/.config/raycast/script-commands` — official Raycast script commands
- `raycast/raycast-script-commands` — personal Raycast script commands
- `warp/.warp/official-themes` — Warp terminal themes
- `nushell/nu_scripts` — community nushell scripts

Note that `~/.config/fish` is a directory symlink into this repo, so repo edits to
`fish/` take effect immediately without re-stowing.

## Backups Directory

Non-stowable backup files live under `backups/` (git-tracked, stow-ignored via root
`.stow-local-ignore`). Each source gets its own subdirectory for isolation.

| Path | Nature |
|---|---|
| `backups/vscode/vscode-extensions.txt` | extension list, auto-maintained by `just update-vscode` |
| `backups/iTerm/Profiles.json` | iTerm2 profile backup |
| `backups/anaconda/base-environment.yml` | archived manifest of the retired conda env |

## Key Configuration Files

- `justfile` — task runner; every recipe body is fish, not bash
- `brew/.Brewfile` — Homebrew manifest (generated by `just brew-dump`)
- `zsh/.zshrc` — main zsh config, oh-my-zsh integration
- `fish/.config/fish/config.fish` — fish startup; `conf.d/*.fish` load in lexical order
- `nushell/autoload/` — modular nushell environment setup
- `warp/.warp/settings.toml` — Warp terminal settings
- `yazi/.config/yazi/package.toml` — yazi plugin packages
- `uv/.config/uv/uv.toml` — Python interpreter preference
- `go/Library/Application Support/go/env` — Go env (`GOPROXY` mirror); applies to every
  `go` invocation including editor-spawned `gopls`, unlike the per-shell vars files
- `.stowrc` — stow defaults, sets `--target=$HOME`

## Language Runtime Strategies

### Scope model

Every ecosystem has up to three scopes, and picking the wrong one is the most common way to
make a mess here. `README.md → Daily Maintenance` documents the commands; these are the rules.

| Scope | Meaning | Reproduced on a new machine? |
| --- | --- | --- |
| Global | machine-wide CLIs and runtimes | only if it has a committed manifest |
| Project | declared in the project's own manifest | yes, from the repo |
| Ephemeral | resolved per command (`uv run --with`, `npx`, `uvx`, `go run pkg@ver`) | no, and it should not be |

- **Homebrew is global-only.** No project scope exists.
- **Never install a library globally to serve one project** — `uv add`, `npm install`
  (no `-g`), `bundle add`, `go get` are project commands; `-g` / `--global` means a CLI tool.
- Manifests that must be committed for global scope: `brew/.Brewfile` (+ `@keep`),
  `asdf/.default-npm-packages`, `rust/.cargo/crates.txt`.
- Manifests that do **not** exist yet, so their global installs are unreproducible:
  gems (`~/.default-gems` is supported by asdf-ruby but absent), Go tools (53 binaries in
  `$GOPATH/bin` from 11 modules, nothing tracked). Say so rather than implying a reset works.
- **Go is the exception to "Homebrew runtimes are dependencies only"**: asdf has no golang
  plugin, so the toolchain is brew's `go`, held in `@keep` deliberately.

### Python

Python is intentionally **not** managed by asdf. Two layers, no overlap:

- **brew** — the only interpreter source (`python@3.13/3.14/3.15`, each present because
  Homebrew formulae depend on it). `python@3.15` backs the global `python3`/`pip3`;
  `~/.local/bin/python` is a symlink to it so bare `python` still resolves.
- **uv** — virtual environments, dependency resolution, tool installs.
  `uv/.config/uv/uv.toml` sets `python-preference = "system"`, because uv otherwise
  prefers Python it downloads itself and silently re-bases new venvs onto that copy.
- **No global package environment by design**: use `uv add` per project, or
  `uv run --with <pkg>` for one-off scripts. Bare `python3 -c "import pandas"`
  deliberately does not work.
- Jupyter lives per project (`uv add --dev ipykernel`); there is no global `jupyter`.
- conda/Anaconda was removed 2026-11-15; its 570-package manifest is archived at
  `backups/anaconda/base-environment.yml`.

### Node / Ruby / Java

- **asdf** — the user-facing manager for `nodejs`, `ruby` and `java` (pinned in
  `asdf/.tool-versions`, set globally via `asdf set -u <tool>`).
- **brew** — `node` and `ruby` may appear in `brew list`, but **only as dependencies**:
  `node` ← `bitwarden-cli`, `ruby` ← `asciidoctor`. Neither is a user-facing runtime and
  neither may be listed in the Brewfile; the leaves-only prune in `just brew-dump` keeps
  them out automatically.
- JVMs: asdf's Java is the only JVM in use. brew `openjdk` was removed 2026-11-15
  together with `plantuml` (its sole dependent); nothing else pulls a JDK.

### npm globals

`~/.default-npm-packages` (repo copy: `asdf/.default-npm-packages`) is the manifest of
global npm tools. Two rules about it are easy to get wrong:

- **asdf-nodejs only reads that file when *installing* a Node version.** If the file
  changes afterwards, nothing syncs it — use `just npm-sync-defaults`.
- **Always go through `with-asdf-node` for global npm operations.** Homebrew may install
  the *same* Node version, and its `npm` resolves `global root` to `/opt/homebrew` rather
  than `~/.asdf/installs/nodejs/<ver>`. In a login fish the asdf shims are prepended so
  bare `npm` is fine, but in GUI-spawned contexts (VSCode tasks, Claude Code, launchd)
  `/opt/homebrew/bin` wins and globals silently land in the wrong prefix. The
  `fish/.config/fish/functions/with-asdf-node.fish` helper pins PATH the same way the
  asdf plugin does, so results no longer depend on the caller.

### Cargo

- `rust/.cargo/crates.txt` is the human-maintained manifest. `just cargo-install-crates`
  installs all of them on a new machine; `just cargo-install <pkg>` installs one and
  appends it to the manifest (deduplicated). Install and update are decoupled:
  `cargo-install-crates` vs `rust-update` (`cargo install-update -a`).

### Lean (elan)

`~/.elan` is **in use — do not treat it as orphaned.** Its binaries live in
`~/.elan/bin` (`elan`, `lean`, `lake`, `leanc`, `leanpkg`, …) and are wired into all three
shells:

| Shell | Wiring |
|---|---|
| fish | `fish/.config/fish/conf.d/lean.fish` → `ensure_add_to_fish_user_paths` |
| zsh | `shell/.config/shell/env.sh` (sourced by `.zshenv`) |
| nushell | `nushell/autoload/13-lean.nu` → `path add` |

Two non-obvious behaviours, both observed on this machine:

- `default_toolchain` in `~/.elan/settings.toml` is `leanprover/lean4:stable`, a **channel
  alias, not a pinned version**. When the channel's release is not installed, `elan show`
  prints `(toolchain will be installed on first use)` and running `lean` outside a project
  directory silently starts a ~900 MB download. Verify resolution with `elan show`.
- elan downloads go through the **system proxy** (`localhost:6152`). When that proxy is
  unhealthy the transfer stalls: the `elan install` process stays alive with a
  `CLOSED`/`ESTABLISHED` socket while `~/.elan/tmp` stops growing. Diagnose with
  `lsof -p <pid> | grep TCP` and a two-sample `du -sk ~/.elan/tmp`; a stale
  `~/.elan/toolchains/*.lock` plus an incomplete `.tmp` dir is safe to remove.

## Shell Configuration Strategy

- **Multi-shell support**: fish is the primary login shell; zsh, bash, and nushell coexist
  for compatibility with tools (especially AI tools) that default to bash/zsh.
- **Shared POSIX environment**: `shell/.config/shell/env.sh` contains common environment
  variables (Homebrew, PATH, locale) in POSIX-compatible syntax, sourced by both bash and
  zsh. Fish uses equivalent setup in `fish/conf.d/` but with fish syntax.
- **Session types**:
  - **Interactive**: Full prompt (starship), aliases, completion systems, key bindings
  - **Non-interactive**: Environment only (for AI tools, scripts, CI)
  - Bash: `.bash_env` for non-interactive; set `BASH_ENV="$HOME/.bash_env"` to enable
  - Zsh: `.zshenv` always loaded (both session types), no additional config needed
- **AI tool integration**: `BASH_ENV` is automatically set in fish, zsh, bash, and launchd
  (for GUI apps). Non-interactive bash sessions automatically load the shared environment.
  Zsh works out of the box. See `SHELL_GUIDE.md` for details.
- **Sensitive variables**: Tokens and API keys go in `*.secure.*` files (gitignored):
  - `shell/.config/shell/env.secure.sh` — shared by bash and zsh
  - `fish/conf.d/*.secure.fish` — fish-specific
  - `zsh/.zprofile_secure.sh` — zsh login shells only
  - `bash/.bash_profile_secure.sh` — bash login shells only
- **Terminal detection**: `fish/conf.d/14-terminal-hijack.fish` and `.zshrc` switch on
  `$TERM_PROGRAM`. The branches are an allowlist that suppresses an "Unknown Terminal"
  message — a branch whose body is a no-op is still load-bearing.
- **Proxy management** (zsh only): automatic system proxy detection, HTTP(S)/SOCKS env
  vars, git proxy sync, and `tp`/`tpe`/`tpd` toggles via `ensure_enable_proxy`.
- **macOS utilities**: fish provides `reset_app_permissions` for managing app permissions.
- **Editor and shell defaults**: `nvim` is `$EDITOR`/`$VISUAL`; fish uses
  `fish_vi_key_bindings`; startup raises `ulimit -n 2048`; lazygit is wrapped as `lg()`
  with cd-on-exit so the parent shell follows the directory you landed in.
- **Terminal toolchain**: starship prompt, zoxide, fzf, lazygit, ghostty, zellij, cmux.

## Homebrew Conventions

`brew/.Brewfile` is generated, but it records **intent**, not the full install set:

- `brew bundle dump` selects on `installed_on_request`, and nothing in Homebrew ever
  clears that bit — so dependency-only packages used to accumulate permanently and
  escaped `brew autoremove`. `just brew-dump` therefore prunes to `brew leaves`
  (installed **and** not a dependency of anything installed).
- Entries that are genuinely wanted but currently *are* someone else's dependency are
  declared in the `@keep` block at the end of the Brewfile. That block is the only
  hand-edited part of the file.
- `@keep` is self-cleaning: an entry that later becomes a top-level leaf is dropped from
  the block and reported once. Without that rule it is emitted twice (hit for real when
  `graphviz` graduated after `plantuml` was removed). `just brew-dump` now asserts
  uniqueness, because a `top-level + hand-kept = total` count hides duplication.
- `brew bundle cleanup --global --force` removes anything outside the dependency
  closure of the Brewfile, which is what reclaims orphaned dependencies.
- Cask `uninstall` stanzas may be `null`; then `brew uninstall --cask` only clears the
  bookkeeping and leaves the data directory behind — check before assuming space is freed.
- **Do not upgrade `macfuse` (or any `auto_updates` cask backed by a pkg + kernel/system
  extension + LaunchDaemon) from an agent session.** Those installs need `sudo`, which
  cannot prompt without a TTY; the upgrade stops half-way — services get booted out while
  files and receipts stay on the old version. Finish it in a real terminal instead.
- `brew outdated` without `--greedy` is the actionable list. Greedy adds casks pinned to
  `version: "latest"` (always reported, zero information) plus self-updating apps.

## Embedded Toolchains (ESP32)

Two ecosystems coexist by choice, and both own their own state directory:

| Stack | State dir | Current size |
|---|---|---|
| eim / ESP-IDF | `~/.espressif` | 14 G |
| PlatformIO | `~/.platformio` | 8.0 G |

**Stay inside each tool's official interface.** These directories are the tools' private
implementation — layout, nesting depth and folder meanings change between versions, and
hand-deleting inside them desynchronises the tool from its own records.

| Need | Use | Do not |
|---|---|---|
| which IDF versions exist / is selected | `eim list`, and `idfSelectedId` in `~/.espressif/tools/eim_idf.json` | read `eim_config.toml` for state (it is a wizard install manifest, not live state; `eim select` deliberately does not rewrite it) |
| which tools a version needs | `eim list-tools <ver>` (and `list-features`) | parse `tools.json` yourself — `versions` is a per-platform list of dicts, not version strings |
| retire an IDF version | `eim remove <ver>` (it also removes that version's activation scripts) | `rm -rf ~/.espressif/v<ver>` |
| reconcile/repair tool state | `eim fix` | hand-restoring individual directories |
| remove stale install temp files | `eim install/fix --cleanup` — this means **temporary files**, *not* old tool versions | assuming `cleanup` garbage-collects toolchains |
| run something in a version context | `eim run <cmd> <ver>` / `eim shell <ver>` | sourcing `activate_idf_<ver>.fish` from a script |
| PIO reclaim | `pio system prune --dry-run` then `pio system prune` | deciding which pio package belongs to which platform |
| retire a PIO platform | `pio pkg uninstall -g -p <spec>` — its packages become prunable afterwards | deleting `~/.platformio/packages/*` directly |
| PIO per-project staleness | `pio pkg outdated -d <project>` (no `-g`; it is project-scoped) | — |

Multi-version coexistence is **normal and expected** in embedded work: a toolchain kept at
two versions because two retained IDF releases each require one is not redundancy. Judge an
artifact by *whether a retained version declares it*, never by size or by version recency.

`eim help-json` is the machine-readable interface — prefer it over grepping human output.

## Update Strategy

`just all` layers in this order: git operations and submodules → Homebrew → fish
plugins → App Store apps → editors (nvim, vscode, yazi) → dev tools (R, asdf, rust) →
AI CLI tools.

## macOS Provenance

Run `just wash-macos-provenance` to clear quarantine and provenance attributes from
downloaded files. It wraps the `wash-macos-provenance` fish function, which uses
`xattr -cr` (not `xattr -d -r`, which errors when an attribute is absent).

## Comment Conventions

- **Comments in code are English only** — `justfile`, `*.fish`, `*.nu`, `*.toml`,
  `*.sh`, and the `@keep` notes in `brew/.Brewfile`. No Chinese in code comments.
  Prose docs (`README.md`, `AGENTS.md`, `PRACTICE.md`) may stay in whatever language
  they are written in; this rule is about code comments and runtime output strings.
- **Keep comments short.** State the constraint or the trap, not the reasoning trail.
  Prefer one line over a paragraph; a comment that re-describes the next line is noise.
- Comments that record a verified failure mode (e.g. "brew's asdf wrapper returns no
  path once stderr is redirected") are worth their length; generic narration is not.

## Important Notes

- **No tests or CI**: this is personal configuration, not a tested package.
- **asdf pinning**: after `just update-asdf`, check `asdf/check-tools-version.nu`, which
  validates tool versions.
- **Brew is global**: `brew bundle --global` targets `~/.Brewfile`, symlinked to
  `brew/.Brewfile`; it is not repo-local.
- **Secrets**: real secret values live in `*.secure.*` files (gitignored and
  stow-ignored); the only committed exception is the encrypted `secrets.*.json`.
