#!/usr/bin/env just --justfile
# https://just.systems/

set shell := ['fish', '-c']
# no dotenv-load: the .env channel would need a gitignore guard; per-recipe env comes
# from shell config, interactive-only niceties from direnv (.envrc)

# List all available recipes
default:
    @just --list


# -- Orchestration --

# Update all components (dotfiles, brew, shells, apps, editors, dev tools, AI tools)
[group('orchestration')]
all: update-dotfiles update-brew update-shells update-dev update-apps update-editors update-ai

# Pull latest changes and update submodules
[group('orchestration')]
update-dotfiles: pull-latest update-submodules

# Update Homebrew packages and casks according to global Brewfile, upgrade all installed packages, cleanup, then refresh man-page completions
[group('orchestration')]
update-brew: brew-update brew-upgrade brew-cleanup update-man-completions

# Update fish shell plugins
[group('orchestration')]
update-shells: update-fish

# Update nvim (AstroNvim + LazyVim), vscode, and yazi plugins
[group('orchestration')]
update-editors: update-nvim update-lazyvim update-vscode update-yazi

# Update R packages, asdf plugins, and rust toolchain
[group('orchestration')]
update-dev: update-r-packages update-asdf rust-update

# Update dws, bailian, claude, codebuddy, skillshare, grok, praisonai, hermes, pi, and codex CLI tools
[group('orchestration')]
update-ai: update-dws update-bailian update-claude update-codebuddy update-skillshare update-grok update-praisonai update-hermes update-pi update-codex

# Pre-flight check: tools, stow wiring, and policy state the recipes depend on (read-only)
[group('orchestration')]
doctor:
    dotfiles-doctor

# Doctor plus slower checks (brew doctor, tscli config decrypt)
[group('orchestration')]
doctor-deep:
    dotfiles-doctor deep


# -- Git --

# Pull latest changes from remote repository
[group('git')]
pull-latest:
    # Pulling latest changes
    git pull
    @echo

# Pull all changes for the submodules
[group('git')]
update-submodules:
    # Pull all changes for the submodules
    git submodule update --remote
    # Record submodule SHAs for review. git submodule status prefixes the SHA
    # with +/-/U when desynced/unmerged: strip it; fail on uninitialized ('-').
    git submodule status | awk '/^-/ { print "uninitialized submodule: " $3 > "/dev/stderr"; exit 1 } { sub(/^[-+U]/, "", $1); print $1, $2 }' > .submodule-versions
    git add .submodule-versions
    @echo "Run 'git diff --cached .submodule-versions' to review, then commit"


# -- Homebrew --

# Update Homebrew formula lists
[group('homebrew')]
brew-update:
    #!/usr/bin/env fish
    if command -v brew >/dev/null 2>&1
    brew update
    echo
    else
    echo "brew not installed; skipping"
    end

# Upgrade Homebrew packages and casks according to global Brewfile, then upgrade all installed packages
[group('homebrew')]
brew-upgrade:
    #!/usr/bin/env fish
    # NOTE: message stays in single quotes; fish double quotes would command-substitute
    if command -v brew >/dev/null 2>&1
    # Install packages missing from Brewfile
    brew bundle --global -v
    # Upgrade all installed packages
    brew upgrade --yes
    echo 'run just brew-upgrade-greedy to upgrade all installed packages (including :latest casks and greedy-outdated ones)'
    echo
    else
    echo "brew not installed; skipping"
    end

# Upgrade Homebrew packages and casks according to global Brewfile, then upgrade all installed packages (greedy: also refresh :latest casks and greedy-outdated ones)
[group('homebrew')]
brew-upgrade-greedy:
    #!/usr/bin/env fish
    if command -v brew >/dev/null 2>&1
    # Install packages missing from Brewfile
    brew bundle --global -v
    # Upgrade all installed packages (greedy: also refresh :latest casks and greedy-outdated ones)
    brew upgrade --yes --greedy
    echo
    else
    echo "brew not installed; skipping"
    end

# Cleanup Homebrew packages and casks according to global Brewfile, then remove unused dependencies and clean up old versions and cache
[group('homebrew')]
brew-cleanup:
    #!/usr/bin/env fish
    if command -v brew >/dev/null 2>&1
    # Remove packages not in Brewfile
    brew bundle cleanup --global --force
    # Remove unused dependencies
    brew autoremove
    # Clean up old versions and cache
    brew cleanup
    echo
    else
    echo "brew not installed; skipping"
    end

# Dump current Homebrew packages to global Brewfile, keeping only intentional tools
[group('homebrew')]
brew-dump:
    #!/usr/bin/env fish
    if not command -v brew >/dev/null 2>&1
    echo "brew not installed; skipping"
    exit 0
    end
    set -l brewfile {{ justfile_directory() }}/brew/.Brewfile
    set -l keep /tmp/brewfile-keep-block
    set -l leaves /tmp/brewfile-leaves

    # 1) Stash the hand-authored @keep block (marker line to EOF) before dumping,
    #    since brew bundle dump rewrites the whole file.
    set -l marker_line (grep -n -m 1 '@keep' $brewfile | cut -d: -f1)
    if test -n "$marker_line"
        sed -n "$marker_line,\$p" $brewfile > $keep
    else
        printf '' > $keep
    end

    # 2) Re-dump: at this point the Brewfile mirrors installed_on_request, noise included.
    brew bundle dump --global --force --no-vscode --no-go --no-cargo --no-npm --no-mas

    # 3) Prune to brew leaves (installed AND not a dependency of anything installed).
    #    installed_on_request is never cleared by Homebrew, so dependencies accumulate
    #    one-way; a leaves predicate self-heals. Consume each entry's description comment
    #    too, or orphan comments are left behind.
    brew leaves | sort > $leaves
    awk -v LEAVES=$leaves '
        BEGIN { while ((getline l < LEAVES) > 0) L[l] = 1 }
        /^# / { c = c $0 "\n"; next }
        /^brew "/ {
            n = $0; sub(/^brew "/, "", n); sub(/".*$/, "", n)
            if (n in L) { printf "%s", c; c = ""; print } else { c = "" }
            next
        }
        { if (c != "") { printf "%s", c; c = "" }; print }
        END { if (c != "") printf "%s", c }
    ' $brewfile > $brewfile.new

    # 4) Reassemble: header + top-level intent + the hand-authored block.
    #    A kept entry that has since become a leaf needs no exception, so drop it from
    #    the block; otherwise it is emitted twice (seen with graphviz after plantuml left).
    set -l tmp $brewfile.tmp
    echo "# AUTO-GENERATED by `just brew-dump`. Do not edit manually." > $tmp
    cat $brewfile.new >> $tmp
    if test -s $keep
        echo >> $tmp
        awk -v LEAVES=$leaves '
            BEGIN { while ((getline l < LEAVES) > 0) L[l] = 1 }
            /^brew "/ { n = $0; sub(/^brew "/, "", n); sub(/".*$/, "", n); if (n in L) next }
            { print }
        ' $keep >> $tmp
    end
    mv $tmp $brewfile
    rm -f $brewfile.new $leaves $keep

    # 5) Report and self-check. Count alone hides duplication, so assert uniqueness too.
    set -l n_brew (grep -c '^brew ' $brewfile); or set n_brew 0
    set -l n_uniq (grep '^brew ' $brewfile | sort -u | wc -l | tr -d ' ')
    set -l n_top (brew leaves | wc -l | tr -d ' ')
    set -l n_keep (math $n_brew - $n_top)
    if test $n_brew -ne $n_uniq
        echo "Duplicate Brewfile entries: "(grep '^brew ' $brewfile | sort | uniq -d | string join ', ') >&2
    end
    if test $n_keep -lt 0
        echo "Prune anomaly: Brewfile has $n_brew entries but leaves has $n_top" >&2
    end
    echo "Brewfile: $n_brew entries = $n_top top-level + $n_keep hand-kept"

# Install a Homebrew formula and sync to Brewfile
[group('homebrew')]
brew-install-formula formula:
    # Installing Homebrew formula: {{ formula }}
    brew install {{ formula }}
    # Sync Brewfile
    just brew-dump
    @echo

# Install a Homebrew cask and sync to Brewfile
[group('homebrew')]
brew-install-cask cask:
    # Installing Homebrew cask: {{ cask }}
    brew install --cask {{ cask }}
    # Sync Brewfile
    just brew-dump
    @echo

# Install a Homebrew package (formula or cask, auto-detected) and sync to Brewfile
[group('homebrew')]
brew-install pkg:
    # Installing Homebrew package: {{ pkg }}
    brew install {{ pkg }}
    # Sync Brewfile
    just brew-dump
    @echo


# -- Shell --

# Update fish plugins
[group('shell')]
update-fish:
    # Updating fish plugins
    fisher update
    @echo

# Regenerate man-page completions; only needed after tools change (brew path covers it
# via update-brew). Writes to ~/.cache/fish/generated_completions, never the repo.
[group('shell')]
update-man-completions:
    # Parsing all man pages in MANPATH (~6s), skipping commands with existing completions
    fish_update_completions
    @echo


# -- Rust / Cargo --

# Update rustup, rust toolchain, and cargo packages
[group('rust')]
rust-update:
    #!/usr/bin/env fish
    if command -v rustup >/dev/null 2>&1; and command -v cargo >/dev/null 2>&1
    # Keeping rustup up to date
    rustup self update
    echo

    # Keeping rust up to date
    rustup update
    echo

    # Keeping rust packages up to date.
    cargo install-update -a
    echo
    else
    echo "rustup/cargo not installed; skipping"
    end

# Install cargo packages from crates.txt manifest (for new machine setup)
[group('rust')]
cargo-install-crates:
    # Installing cargo packages from manifest (binstall with automatic fallback)
    grep -v '^#' {{ justfile_directory() }}/rust/.cargo/crates.txt | grep -v '^$$' | xargs -I {} cargo binstall --no-confirm {}
    @echo

# Install a cargo package (binstall preferred, automatic fallback to source) and sync to crates.txt
[group('rust')]
cargo-install pkg:
    # Installing cargo package: {{ pkg }} (binstall with automatic fallback)
    cargo binstall --no-confirm {{ pkg }}
    # Append package to crates.txt if not already present
    grep -qx '{{ pkg }}' {{ justfile_directory() }}/rust/.cargo/crates.txt || echo '{{ pkg }}' >> {{ justfile_directory() }}/rust/.cargo/crates.txt
    @echo

# Install a cargo package from source only (no binstall) and sync to crates.txt
[group('rust')]
cargo-install-source pkg:
    # Installing cargo package from source: {{ pkg }}
    cargo install {{ pkg }}
    # Append package to crates.txt if not already present
    grep -qx '{{ pkg }}' {{ justfile_directory() }}/rust/.cargo/crates.txt || echo '{{ pkg }}' >> {{ justfile_directory() }}/rust/.cargo/crates.txt
    @echo

# Install a cargo package via binstall only (no fallback to source)
[group('rust')]
cargo-binstall pkg:
    # Installing cargo package via binstall only: {{ pkg }}
    cargo binstall --no-confirm --disable-strategies compile {{ pkg }}
    # Append package to crates.txt if not already present
    grep -qx '{{ pkg }}' {{ justfile_directory() }}/rust/.cargo/crates.txt || echo '{{ pkg }}' >> {{ justfile_directory() }}/rust/.cargo/crates.txt
    @echo


# -- Node / npm --

# Update npm packages globally in the active asdf Node
[group('node')]
npm-update:
    # Update npm packages globally in the active asdf Node
    with-asdf-node npm update -g
    asdf reshim nodejs
    @echo

# Check for outdated npm packages globally
[group('node')]
npm-check-outdated:
    #!/usr/bin/env fish
    # npm outdated exits 1 just for finding something outdated, so a non-zero status
    # alone is not failure. Fail only when it printed nothing. stderr stays visible.
    set -l out (with-asdf-node npm outdated -g)
    set -l code $status

    if test -z "$out"
        if test $code -ne 0
            echo "npm outdated failed (exit $code)" >&2
            exit $code
        end
        echo "All global npm packages are up to date"
        exit 0
    end

    printf '%s\n' $out
    echo ""
    echo (count $out)" lines outdated. Upgrade with: just npm-update"

# List all globally installed npm packages
[group('node')]
npm-list:
    # List globally installed npm packages of the active asdf Node
    with-asdf-node npm list -g --depth=0
    @echo

# Install packages listed in ~/.default-npm-packages that the active Node is missing
[group('node')]
npm-sync-defaults:
    #!/usr/bin/env fish
    set -l pkgs_file $HOME/.default-npm-packages
    if not test -e $pkgs_file
        echo "No package file: $pkgs_file" >&2
        exit 1
    end

    # Pin the target env: brew may ship the same Node version, whose npm resolves
    # global root to /opt/homebrew. Without pinning, installs land there instead.
    set -l node_dir (resolve-asdf-node)
    or exit 1
    set -lx PATH $node_dir/bin $PATH

    npm --version >/dev/null
    or begin
        echo "npm is not usable in $node_dir" >&2
        exit 1
    end

    # One spec per line, first token only; blanks and # comments skipped.
    # Limitation: trailing npm flags per line are not forwarded.
    set -l specs (awk 'NF && $1 !~ /^#/ { printf "%s\n", $1 }' $pkgs_file)
    if test (count $specs) -eq 0
        echo "$pkgs_file lists no packages" >&2
        exit 1
    end

    # npm ls exits 1 on an unsatisfied tree; we only read its JSON, stderr stays visible.
    set -l installed (npm ls --global --depth=0 --json | jq -r '.dependencies // {} | keys[]')

    set -l inst_file (mktemp)
    printf '%s\n' $installed >$inst_file
    # Compare by name: strip a trailing @version/@tag but keep a leading @scope.
    set -l missing (awk -v ins=$inst_file '
        BEGIN { while ((getline n < ins) > 0) I[n] = 1 }
        NF && $1 !~ /^#/ {
            spec = $1
            name = spec
            if (substr(name, 1, 1) == "@") {
                if (match(substr(name, 2), /@/)) name = substr(name, 1, RSTART)
            } else if (match(name, /@/)) {
                name = substr(name, 1, RSTART - 1)
            }
            if (!(name in I)) printf "%s\n", spec
        }' $pkgs_file)
    rm -f $inst_file

    echo "Node:    $node_dir"
    echo "Wanted:  "(count $specs)"  Installed: "(count $installed)
    if test (count $missing) -eq 0
        echo "Nothing missing; no changes made"
        exit 0
    end

    # No @echo here: the @ prefix is just's per-line syntax and would become a
    # literal command named `@echo` once the body runs as one fish script.
    echo "Missing: $missing"
    npm install --global $missing
    asdf reshim nodejs


# -- Editor --

# Update AstroNvim and Mason packages
[group('editor')]
update-nvim:
    #!/usr/bin/env fish
    # Updating AstroNvim (skipped if nvim is not installed)
    # Explicit sync trio, not AstroUpdate: its internal async MasonToolsUpdate races
    # MasonToolsUpdateSync into a deadlock (mid-install packages never get on_close)
    # timeout 600 bounds proxy stalls so a hang cannot block the rest of `just all`
    if command -v nvim >/dev/null 2>&1
    timeout 600 nvim --headless "+Lazy! sync" "+lua require('nvim-treesitter').update():wait()" "+MasonToolsUpdateSync" "+qa!" 2>&1 || echo "nvim/AstroNvim update failed (non-fatal)"
    else
    echo "nvim not installed; skipping"
    end

# Update LazyVim (NVIM_APPNAME=lazyvim, omarchy-nvim aligned; see lazyvim/ package)
[group('editor')]
update-lazyvim:
    #!/usr/bin/env fish
    # Sync per committed lazy-lock; timeout bounds proxy stalls (non-fatal)
    if command -v nvim >/dev/null 2>&1
    env NVIM_APPNAME=lazyvim timeout 600 nvim --headless "+Lazy! sync" "+qa!" 2>&1 || echo "LazyVim update failed (non-fatal)"
    else
    echo "nvim not installed; skipping"
    end

# Update vscode extensions and export list to file
[group('editor')]
update-vscode:
    #!/usr/bin/env fish
    if command -v code >/dev/null 2>&1
    # Update vscode extensions
    code --update-extensions
    # Export vscode extension list to file
    code --list-extensions > {{ justfile_directory() }}/backups/vscode/vscode-extensions.txt
    echo
    else
    echo "code CLI not installed; skipping"
    end

# Export vscode extension list to file
[group('editor')]
export-vscode-extensions:
    # Export vscode extension list to file
    code --list-extensions > {{ justfile_directory() }}/backups/vscode/vscode-extensions.txt
    @echo

# Update yazi plugins
[group('editor')]
update-yazi:
    #!/usr/bin/env fish
    if command -v ya >/dev/null 2>&1
    # Update yazi plugins
    ya pkg upgrade
    echo
    else
    echo "ya not installed; skipping"
    end


# -- AI Tools --

# Update claude CLI
[group('ai')]
update-claude:
    #!/usr/bin/env fish
    if command -v claude >/dev/null 2>&1
    claude update
    echo
    else
    echo "claude not installed; skipping"
    end

# Update DingTalk Workspace CLI (dws) -- binary only, never touches skills.
# Verified v1.0.73: `dws upgrade` (without the flag) full-overwrites its
# official dingtalk-* skills into ~/.agents/skills plus symlink dirs for
# every detected agent, and installs the same way unless the pipe carries
# `DWS_NO_SKILLS=1` to sh (install form: curl .../install.sh | DWS_NO_SKILLS=1 sh).
# `--skip-skills` confines upgrade to the binary alone.
# Skillshare owns skill distribution instead: ~/.dws/skills/multi is linked
# as the `_dws` source (skillshare link ~/.dws/skills/multi --name _dws),
# all 16 skills are disabled in .skillignore and enabled per skill on demand.
# Refresh skill contents after a binary upgrade with:
#   python3 ~/dotfiles/scripts/dws-bundle-refresh.py   (official primitives only; see its docstring)
#   skillshare sync
[group('ai')]
update-dws:
    #!/usr/bin/env fish
    if command -v dws >/dev/null 2>&1
    dws upgrade --skip-skills -y
    echo
    else
    echo "dws not installed; skipping"
    end

# Update Bailian CLI & its plugins
[group('ai')]
update-bailian:
    #!/usr/bin/env fish
    if command -v bailian >/dev/null 2>&1
    bailian update
    echo
    else
    echo "bailian not installed; skipping"
    end

# Update Skillshare CLI
[group('ai')]
update-skillshare:
    #!/usr/bin/env fish
    if command -v skillshare >/dev/null 2>&1
    skillshare upgrade --force
    echo
    else
    echo "skillshare not installed; skipping"
    end

# Update CodeBuddy CLI
[group('ai')]
update-codebuddy:
    #!/usr/bin/env fish
    if command -v codebuddy >/dev/null 2>&1
    codebuddy update
    echo
    else
    echo "codebuddy not installed; skipping"
    end

# Update Grok Build CLI (native updater; also self-downloads in the background, applied on restart)
[group('ai')]
update-grok:
    #!/usr/bin/env fish
    if command -v grok >/dev/null 2>&1
    grok update
    echo
    else
    echo "grok not installed; skipping"
    end

# Update PraisonAI CLI (delegates internally to uv/pipx/pip depending on install channel)
[group('ai')]
update-praisonai:
    #!/usr/bin/env fish
    if command -v praisonai >/dev/null 2>&1
    praisonai upgrade
    echo
    else
    echo "praisonai not installed; skipping"
    end

# Update Hermes Agent (snapshots config, pulls update, validates syntax with rollback)
[group('ai')]
update-hermes:
    #!/usr/bin/env fish
    if command -v hermes >/dev/null 2>&1
    hermes update
    echo
    else
    echo "hermes not installed; skipping"
    end

# Update pi CLI, extensions, and model catalogs
[group('ai')]
update-pi:
    #!/usr/bin/env fish
    if command -v pi >/dev/null 2>&1
    pi update --all
    echo
    else
    echo "pi not installed; skipping"
    end

# Update Codex CLI (delegates to `brew upgrade --cask codex` when installed via Homebrew)
[group('ai')]
update-codex:
    #!/usr/bin/env fish
    if command -v codex >/dev/null 2>&1
    codex update
    echo
    else
    echo "codex not installed; skipping"
    end


# -- Embedded (ESP32) --

# Show ESP-IDF / PlatformIO status from their own commands. Never parses internals,
# never deletes.
[group('embedded')]
audit-embedded:
    #!/usr/bin/env fish
    audit-embedded

# Same report, plus the official commands to prune. Deletes nothing itself: pruning
# belongs to eim/pio, run by hand. No parameterised wrapper because just hands
# shebang recipes neither $args nor $argv, so a `force` branch would never fire.
[group('embedded')]
prune-embedded:
    #!/usr/bin/env fish
    audit-embedded
    echo ""
    echo "== Retire an IDF version (eim also removes its activation scripts) =="
    echo "   eim remove <ver>        # e.g. eim remove v5.4.2"
    echo "   eim select <ver>        # switch the selected version"
    echo ""
    echo "== Repair tool state officially; never add/remove dirs under tools/ by hand =="
    echo "   eim fix                 # reinstall tools and dependencies"
    echo ""
    echo "== PlatformIO: let pio decide package ownership =="
    echo "   pio system prune --dry-run      # see what pio itself would reclaim"
    echo "   pio system prune                # reclaim after confirmation"
    echo "   pio pkg uninstall -g -p <spec>  # retire a platform; then its packages become prunable"


# -- Apps (macOS) --

# Check outdated applications from App Store
[group('apps')]
update-apps:
    #!/usr/bin/env fish
    # Checking outdated applications from AppStore
    if test (uname) = Darwin
    if command -v mas >/dev/null 2>&1
    mas outdated || true
    mas upgrade || echo "mas upgrade failed or nothing to update"
    else
    echo "mas not installed; skipping"
    end
    else
    echo "App Store updates are macOS-only; skipping"
    end


# -- Dev Tools --

# Update asdf plugin repositories and check tool versions
[group('dev')]
update-asdf:
    #!/usr/bin/env fish
    if command -v asdf >/dev/null 2>&1
    # Updating asdf plugin repositories
    asdf plugin update --all
    {{ justfile_directory() }}/asdf/check-tools-version.nu
    echo
    else
    echo "asdf not installed; skipping"
    end

# Upgrade asdf runtimes: check, install, promote (asdf set -u), prune old versions after confirmation
[group('dev')]
asdf-upgrade:
    #!/usr/bin/env fish
    {{ justfile_directory() }}/asdf/upgrade-runtimes.nu

# Update R packages (without prompting)
[group('dev')]
update-r-packages:
    #!/usr/bin/env fish
    if command -v Rscript >/dev/null 2>&1
    # Updating R packages
    Rscript -e 'update.packages(ask = FALSE)'
    echo
    else
    echo "Rscript not installed; skipping"
    end


# -- Maintenance --

# Wash macOS provenance attributes from the project root
[group('maintenance')]
wash-macos-provenance:
    # Washing macOS provenance attributes from project root
    wash-macos-provenance {{ justfile_directory() }}

# Clean package manager caches using each tool's native command.
# No manual `rm` — only tool-managed cache cleanup.
# Aggressive (requires re-download on next use): `go clean -modcache`, `brew cleanup --prune=all`
# Safe (keeps current project deps): all others
[group('maintenance')]
clean-tools-cache:
    cargo cache --autoclean
    npm cache clean --force
    dotnet nuget locals all --clear
    uv cache prune
    gem cleanup
    go clean -cache
    go clean -modcache
    brew cleanup --prune=all
    @echo
