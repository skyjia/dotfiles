# Shell Configuration Guide

## Overview

This dotfiles repository manages three shell environments:
- **Fish** (primary login shell) - Full-featured with utility functions
- **Bash** (compatibility) - For AI tools and scripts that default to bash
- **Zsh** (compatibility) - For AI tools and scripts that default to zsh

All three shells share a common POSIX environment for consistency.

## Architecture

### Shared Environment (`shell/`)

The `shell/.config/shell/env.sh` file contains POSIX-compatible environment setup:
- Homebrew shellenv
- PATH additions for tools (cargo, golang, openssl, curl, postgresql, etc.)
- Language locale settings
- Tool-specific environment variables

Both bash and zsh source this file, ensuring consistent environment across shells.

**Sensitive variables** (tokens, API keys) go in `shell/.config/shell/env.secure.sh` (gitignored).

### Bash Configuration (`bash/`)

| File | Purpose | When Loaded |
|------|---------|-------------|
| `.bash_profile` | Login shell setup | SSH login, terminal login |
| `.bashrc` | Interactive shell config | Interactive bash sessions |
| `.bash_env` | Non-interactive environment | Scripts, AI tools (via `BASH_ENV`) |
| `.bash_login` | Non-login interactive shell | New terminal tabs |

### Zsh Configuration (`zsh/`)

| File | Purpose | When Loaded |
|------|---------|-------------|
| `.zshenv` | Always loaded (both session types) | Every zsh invocation |
| `.zshrc` | Interactive shell config | Interactive zsh sessions |
| `.zlogin` | Login shell config | Login shells (after .zshrc) |
| `.zprofile` | Login shell secure config | Login shells (secure vars) |

## For AI Tools

AI tools (Claude Code, Cursor, etc.) often invoke bash or zsh to run commands. To ensure Homebrew and other tools are available:

### Automatic Configuration (Already Set Up)

`BASH_ENV` is automatically configured in multiple places:

1. **Fish shell** (login shell): `fish/conf.d/02-vars.fish`
2. **Zsh shell**: `zsh/.zshenv`
3. **Bash shell**: `shell/.config/shell/env.sh`
4. **macOS GUI apps**: `~/Library/LaunchAgents/com.skyjia.dotfiles.bash-env.plist`

This means you don't need to manually configure anything — it just works!

### How It Works

- **Terminal sessions**: BASH_ENV is inherited from your login shell (fish)
- **GUI apps** (VSCode, Cursor, etc.): BASH_ENV is set via launchd at login
- **Non-interactive bash**: Automatically loads `.bash_env` → `env.sh` → Homebrew tools available
- **Zsh**: Automatically loads `.zshenv` → `env.sh` → Homebrew tools available (no BASH_ENV needed)

### Testing

Verify the setup works:

```bash
# Test non-interactive bash
BASH_ENV="$HOME/.bash_env" bash -c 'which brew'

# Test non-interactive zsh
zsh -c 'which brew'
```

Both should output `/opt/homebrew/bin/brew`.

## Managing Sensitive Variables

### Shared (bash + zsh)

Edit `~/.config/shell/env.secure.sh`:

```bash
export HOMEBREW_GITHUB_API_TOKEN="github_pat_..."
export GEMINI_API_KEY="AIza..."
export AWS_ACCESS_KEY_ID="..."
```

This file is gitignored but symlinked by stow, so it's loaded by both bash and zsh.

### Bash-specific (login shells only)

Create `~/.bash_profile_secure.sh` for bash-specific secrets:

```bash
export BASH_SECRET="..."
```

### Zsh-specific (login shells only)

Create `~/.zprofile_secure.sh` for zsh-specific secrets:

```bash
export ZSH_SECRET="..."
```

### Fish-specific

Create files in `~/.config/fish/conf.d/*.secure.fish`:

```fish
set -gx FISH_SECRET "..."
```

## Adding New Environment Variables

### Non-sensitive (committed to git)

Add to `shell/.config/shell/env.sh`:

```bash
export MY_TOOL_PATH="$HOME/.mytool/bin"
export PATH="$MY_TOOL_PATH:$PATH"
```

This automatically applies to bash and zsh. Add equivalent to fish in `fish/conf.d/`.

### Sensitive (gitignored)

Add to `shell/.config/shell/env.secure.sh` (bash + zsh) or shell-specific secure files.

## Troubleshooting

### Homebrew not found in bash

Check that `BASH_ENV` is set:

```bash
echo $BASH_ENV
# Should output: /Users/yourname/.bash_env
```

If not set, add it to your system environment or launch agent.

### Environment variables not loaded

Verify symlinks exist:

```bash
ls -la ~/.config/shell
# Should show: env.sh -> ../../dotfiles/shell/.config/shell/env.sh
```

Re-stow if needed:

```bash
cd ~/dotfiles && stow shell bash zsh
```

### Secure file not loaded

Check that the secure file exists and is not ignored by stow:

```bash
ls -la ~/.config/shell/env.secure.sh
# Should exist (may be empty if you haven't added secrets yet)
```

The file should be a regular file (not a symlink issue) and gitignored but not stow-ignored.
