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

Run `just --list` for the task list; every recipe carries a doc comment and
`just <recipe> --dry-run` shows exactly what it will run. `just doctor` is a read-only
pre-flight check of the tools, stow wiring, and policy state the recipes depend on
(`scripts/dotfiles-doctor`; `just doctor-deep` adds the slower probes). All `update-*`
recipes guard their tool with `command -v` and print a skip line instead of failing.

### Editor Updates

```bash
just update-nvim      # AstroNvim + Mason (explicit headless-safe sync trio, timeout-capped)
just update-lazyvim   # LazyVim (NVIM_APPNAME=lazyvim)
just update-yazi      # yazi plugins
```

## Stow Packages

Top-level directories are stowable packages applied via `stow package_name`. All
symlinks target `$HOME` (configured in `.stowrc`). Most are single-app config dirs
whose purpose is obvious from `ls`; the ones with non-obvious policy are:

| Package | Contents |
|---|---|
| `shell/` | POSIX-compatible shared environment (sourced by bash and zsh) |
| `scripts/` | Utility scripts stowed to `~/.local/scripts` (added to PATH) |
| `bash/` | Bash configuration (login, interactive, non-interactive sessions) |
| `zsh/` | Zsh configuration (sources shared env from `shell/`) |
| `fish/` | Fish shell configuration, `conf.d/` snippets, utility functions |
| `brew/` | Homebrew manifest (`brew/.Brewfile`, applied globally) |
| `rust/` | Rust/cargo configuration incl. `crates.txt` manifest |
| `go/` | Go env file (`GOPROXY` mirror) — stowed to `~/Library/Application Support/go/env` |
| `nushell/` | real files under `config/`; in-package symlinks expose both `~/.config/nushell` and `~/Library/Application Support/nushell` so stray tool writes still land in the repo |
| `uv/` | uv configuration (`uv.toml`) — Python interpreter policy |
| `tscli/` | `.tscli.yaml` (Tailscale API CLI) — committed, but secrets only as AGE ciphertext; the AGE private key lives in the macOS Keychain |
| `lazyvim/` | LazyVim config aligned with Omarchy's `omarchy-nvim` defaults (see README); runs via `NVIM_APPNAME=lazyvim` / `lv`, fully isolated from the AstroNvim `nvim` default |
| `raycast/` | Raycast writes runtime state into this stowed dir — `config.json` (may hold a GitHub token) and the `ray publish` staging clone `public-extensions-fork/`; both gitignored by design, never track them and never submodule-ize the clone |

### Scripts Package

The `scripts/` package contains utility scripts (fish, bash, zsh) that are stowed to
`~/.local/scripts` (not `$HOME`). This directory is added to `$PATH` by both
`shell/.config/shell/env.sh` (bash/zsh) and `fish/.config/fish/conf.d/03-user-local-paths.fish`.

Scripts are organized flat in `scripts/` (no subdirectories), use clear descriptive
names, and are stowed with `stow -t ~/.local/scripts scripts`.

Non-stowable directories:
- `logs/` — debug log output (not a stow package)
- `docs/` — user manuals (`SHELL_GUIDE.md`, `PRACTICE.md`); never stow

## Git Submodules

Submodules (see `.gitmodules`) must be updated together; `just update-dotfiles` or
`just all` does this.

Note that `~/.config/fish` is a directory symlink into this repo, so repo edits to
`fish/` take effect immediately without re-stowing.

## Backups Directory

Non-stowable backup files live under `backups/` (git-tracked, stow-ignored via root
`.stow-local-ignore`), one subdirectory per source. `backups/vscode/vscode-extensions.txt`
is auto-maintained by `just update-vscode`.

## Key Configuration Files

- `justfile` — task runner; every recipe body is fish, not bash
- `go/Library/Application Support/go/env` — Go env (`GOPROXY` mirror); applies to every
  `go` invocation including editor-spawned `gopls`, unlike the per-shell vars files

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
| nushell | `nushell/config/autoload/13-lean.nu` → `path add` |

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
- **Nushell mirrors fish `conf.d/`**: `nushell/config/autoload/*.nu` share file names with
  their fish counterparts. Nu 0.117 gotchas (all verified on this machine): guard
  interactive-only config with `$nu.is-interactive` (there is no `is-interactive` command);
  generated inits (starship/zoxide/moonbit) must be `save`d into `vendor/autoload/` because
  `cmd | source` and top-level `export def` are invalid in startup scripts; autoload-defined
  commands are invisible to `nu -c` — test registration in an interactive session; direnv
  has no `hook nu` target, use the cookbook `env_change.PWD` hook recipe instead;
  `$nu.home-path` was renamed to `$nu.home-dir` (old name breaks `source` strings at
  parse time with `column_not_found`, printed on every startup).
- **Session types**:
  - **Interactive**: Full prompt (starship), aliases, completion systems, key bindings
  - **Non-interactive**: Environment only (for AI tools, scripts, CI)
  - Bash: `.bash_env` for non-interactive; set `BASH_ENV="$HOME/.bash_env"` to enable
  - Zsh: `.zshenv` always loaded (both session types), no additional config needed
- **AI tool integration**: `BASH_ENV` is automatically set in fish, zsh, bash, and launchd
  (for GUI apps). Non-interactive bash sessions automatically load the shared environment.
  Zsh works out of the box. See `docs/SHELL_GUIDE.md` for details.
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
- **Terminal toolchain**: starship prompt, zoxide, fzf, lazygit, ghostty, zellij.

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

| Stack | State dir |
|---|---|
| eim / ESP-IDF | `~/.espressif` |
| PlatformIO | `~/.platformio` |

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

## macOS Provenance

Run `just wash-macos-provenance` to clear quarantine and provenance attributes from
downloaded files. It wraps the `wash-macos-provenance` fish function, which uses
`xattr -cr` (not `xattr -d -r`, which errors when an attribute is absent).

## Comment Conventions

- **Comments in code are English only** — `justfile`, `*.fish`, `*.nu`, `*.toml`,
  `*.sh`, and the `@keep` notes in `brew/.Brewfile`. No Chinese in code comments.
  Prose docs (`README.md`, `AGENTS.md`, `docs/*`) may stay in whatever language
  they are written in; this rule is about code comments and runtime output strings.
- **Keep comments short.** State the constraint or the trap, not the reasoning trail.
  Prefer one line over a paragraph; a comment that re-describes the next line is noise.
- Comments that record a verified failure mode (e.g. "brew's asdf wrapper returns no
  path once stderr is redirected") are worth their length; generic narration is not.

## Important Notes

- **Tailscale operations**: manage the tailnet via `tscli` (API; profile `tail2cec99.ts.net`).
  This machine's VPN is Surge-managed — its bundled Tailscale client carries the connection;
  the standalone `tailscale` daemon is installed but **unused** (keep it, don't "fix" it,
  don't route tailnet tasks through it). Trap: the Tailscale API answers **404, not 403**,
  when the OAuth client lacks a scope — treat 404 on a valid tailnet as "scope not granted".
- **No tests or CI**: this is personal configuration, not a tested package.
- **asdf pinning**: after `just update-asdf`, check `asdf/check-tools-version.nu`, which
  validates tool versions.
- **Brew is global**: `brew bundle --global` targets `~/.Brewfile`, symlinked to
  `brew/.Brewfile`; it is not repo-local.
- **Secrets**: real secret values live in `*.secure.*` files (gitignored and
  stow-ignored); committed exceptions are the encrypted `secrets.*.json` and
  `tscli/.tscli.yaml` (AGE ciphertext; private key in the macOS Keychain, read via
  `security find-generic-password -s tscli-age -w`). Trap: age ≥ 1.4 keygens
  PQ-hybrid identities that tscli (age v1.3 library) cannot read — generate with
  `age-keygen -pq=false`.
