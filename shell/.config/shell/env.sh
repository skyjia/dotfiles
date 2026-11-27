# POSIX-compatible environment setup
# Sourced by bash and zsh (both interactive and non-interactive sessions)
# This file contains no sensitive information.

# Language locale
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8
export LC_CTYPE="en_US.UTF-8"

# Set BASH_ENV for non-interactive bash sessions (self-referential for sub-shells)
export BASH_ENV="$HOME/.bash_env"

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"
export HOMEBREW_FORCE_BREWED_CURL=1

# User local bins
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"

# Cargo
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

# Golang
export GOPATH="$HOME/Codes/go"
export PATH="$GOPATH/bin:$PATH"

# dotnet
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$DOTNET_ROOT:$DOTNET_ROOT/tools:$PATH"

# OpenSSL 4.0 (Homebrew)
if command -v brew >/dev/null 2>&1; then
    _brew_openssl=$(brew --prefix openssl@4)
    if [ -d "$_brew_openssl" ]; then
        export PATH="$_brew_openssl/bin:$PATH"
        export LDFLAGS="-L$_brew_openssl/lib $LDFLAGS"
        export CPPFLAGS="-I$_brew_openssl/include $CPPFLAGS"
        export PKG_CONFIG_PATH="$_brew_openssl/lib/pkgconfig:$PKG_CONFIG_PATH"
    fi
    unset _brew_openssl

    # curl (via Homebrew)
    _brew_curl=$(brew --prefix curl)
    if [ -d "$_brew_curl" ]; then
        export PATH="$_brew_curl/bin:$PATH"
    fi
    unset _brew_curl

    # PostgreSQL 18 (Homebrew)
    _brew_pgsql=$(brew --prefix postgresql@18)
    if [ -d "$_brew_pgsql" ]; then
        export PATH="$_brew_pgsql/bin:$PATH"
    fi
    unset _brew_pgsql
fi

# Android SDK
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"

# Flutter (fvm default version)
if [ -d "$HOME/fvm/default/bin" ]; then
    export PATH="$PATH:$HOME/fvm/default/bin"
fi

# cocoapods
export GEM_HOME="$HOME/.gem"
export PATH="$GEM_HOME/bin:$PATH"

# Rust mirror (rsproxy.cn)
export RUSTUP_DIST_SERVER="https://rsproxy.cn"
export RUSTUP_UPDATE_ROOT="https://rsproxy.cn/rustup"

# Lean (elan)
export PATH="$PATH:$HOME/.elan/bin"

# Load secure environment variables (tokens, API keys, etc.)
if [ -f "${HOME}/.config/shell/env.secure.sh" ]; then
    . "${HOME}/.config/shell/env.secure.sh"
fi
