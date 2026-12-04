# POSIX-compatible environment setup
# Sourced by bash and zsh (both interactive and non-interactive sessions)
# This file contains no sensitive information.

# Add path to PATH with deduplication
# Usage: _add_to_path "/path/to/dir" [prepend|append]
_add_to_path() {
    local path_to_add="$1"
    local position="${2:-prepend}"

    # Check if path already exists
    case ":$PATH:" in
        *":$path_to_add:"*) return ;;
    esac

    if [ "$position" = "prepend" ]; then
        export PATH="$path_to_add:$PATH"
    else
        export PATH="$PATH:$path_to_add"
    fi
}

# Language locale
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8
export LC_CTYPE="en_US.UTF-8"

# Set BASH_ENV for non-interactive bash sessions (self-referential for sub-shells)
export BASH_ENV="$HOME/.bash_env"

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"
export HOMEBREW_FORCE_BREWED_CURL=1

# asdf shims ahead of /opt/homebrew/bin (shared logic, also re-run in zsh
# login shells where /etc/zprofile path_helper reorders PATH after .zshenv)
. "$HOME/.config/shell/asdf-shims.sh"

# User local bins
_add_to_path "$HOME/bin"
_add_to_path "$HOME/.local/bin"
_add_to_path "$HOME/.local/scripts"

# Cargo
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

# Golang
export GOPATH="$HOME/Codes/go"
_add_to_path "$GOPATH/bin"

# dotnet
export DOTNET_ROOT="$HOME/.dotnet"
_add_to_path "$DOTNET_ROOT"
_add_to_path "$DOTNET_ROOT/tools"

# Homebrew tools (cached prefix to avoid multiple subprocess calls)
if command -v brew >/dev/null 2>&1; then
    _brew_prefix="$(brew --prefix)"

    # OpenSSL 4.0
    _brew_openssl="$_brew_prefix/opt/openssl@4"
    if [ -d "$_brew_openssl" ]; then
        _add_to_path "$_brew_openssl/bin"
        export LDFLAGS="-L$_brew_openssl/lib $LDFLAGS"
        export CPPFLAGS="-I$_brew_openssl/include $CPPFLAGS"
        export PKG_CONFIG_PATH="$_brew_openssl/lib/pkgconfig:$PKG_CONFIG_PATH"
    fi

    # curl
    _brew_curl="$_brew_prefix/opt/curl"
    if [ -d "$_brew_curl" ]; then
        _add_to_path "$_brew_curl/bin"
    fi

    # PostgreSQL 18
    _brew_pgsql="$_brew_prefix/opt/postgresql@18"
    if [ -d "$_brew_pgsql" ]; then
        _add_to_path "$_brew_pgsql/bin"
    fi

    unset _brew_prefix _brew_openssl _brew_curl _brew_pgsql
fi

# Android SDK
export ANDROID_HOME="$HOME/Library/Android/sdk"
_add_to_path "$ANDROID_HOME/platform-tools" "append"
_add_to_path "$ANDROID_HOME/cmdline-tools/latest/bin" "append"

# Flutter (fvm default version)
if [ -d "$HOME/fvm/default/bin" ]; then
    _add_to_path "$HOME/fvm/default/bin" "append"
fi

# cocoapods
export GEM_HOME="$HOME/.gem"
_add_to_path "$GEM_HOME/bin"

# Rust mirror (rsproxy.cn)
export RUSTUP_DIST_SERVER="https://rsproxy.cn"
export RUSTUP_UPDATE_ROOT="https://rsproxy.cn/rustup"

# Lean (elan)
_add_to_path "$HOME/.elan/bin" "append"

# LM Studio CLI
_add_to_path "$HOME/.lmstudio/bin" "append"

# CodeBuddy CLI
_add_to_path "$HOME/.codebuddy/bin"

# Obsidian CLI
_add_to_path "/Applications/Obsidian.app/Contents/MacOS" "append"

# Atopile CLI
if [ -f "$HOME/Library/Application Support/Code/User/globalStorage/atopile.atopile/uv/env" ]; then
    . "$HOME/Library/Application Support/Code/User/globalStorage/atopile.atopile/uv/env"
fi

# asdf Java (set JAVA_HOME)
if [ -f "$HOME/.asdf/plugins/java/set-java-home.bash" ]; then
    . "$HOME/.asdf/plugins/java/set-java-home.bash"
elif [ -f "$HOME/.asdf/plugins/java/set-java-home.zsh" ]; then
    . "$HOME/.asdf/plugins/java/set-java-home.zsh"
fi

# Editor
export VISUAL="nvim"
export EDITOR="$VISUAL"

# Load secure environment variables (tokens, API keys, etc.)
if [ -f "${HOME}/.config/shell/env.secure.sh" ]; then
    . "${HOME}/.config/shell/env.secure.sh"
fi
