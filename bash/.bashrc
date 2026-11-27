# Bash interactive shell configuration
# Only loaded for interactive sessions

# Exit early if not interactive
case $- in
    *i*) ;;
      *) return ;;
esac

# GPG
export GPG_TTY=$(tty)

# Default editor
export VISUAL="nvim"
export EDITOR="$VISUAL"

# Prompt (Starship)
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

# Zoxide (better cd)
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi

# thefuck (command correction)
if command -v thefuck >/dev/null 2>&1; then
    eval "$(thefuck --alias)"
fi

# fzf (fuzzy finder)
if [ -f ~/.fzf.bash ]; then
    . ~/.fzf.bash
fi

# Useful aliases
alias lg='lazygit'
alias ll='ls -lah'
alias la='ls -A'

# Increase open file limit
ulimit -S -n 2048

# Bash completion
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi

# Homebrew bash completion
if [ -n "$HOMEBREW_PREFIX" ]; then
    if [ -r "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh" ]; then
        . "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh"
    else
        for_completions=$(brew --prefix)/share/bash-completion/bash_completion
        if [ -r "$for_completions" ]; then
            . "$for_completions"
        fi
    fi
fi
