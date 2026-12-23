function _fish_eza_ls --wraps eza
    if set -q eza_params; and test -n "$eza_params"
        set -l params (string split ' ' -- $eza_params)
        command eza $params $argv
    else
        command eza --git \
            --icons \
            --group \
            --group-directories-first \
            --time-style=long-iso \
            --color-scale=all \
            $argv
    end
end

function _fish_eza_uninstall --on-event fish-eza_uninstall
    functions --erase _fish_eza_auto_ls _fish_eza_ls
    functions --erase rls ls la lx l ll llm lt tree
end

status is-interactive; or return
test "$TERM" = dumb; and return

if not command -q eza
    echo "fish-eza: eza is not installed" >&2
    return
end

# Automatically list directory contents when changing directories
function _fish_eza_auto_ls --on-variable PWD
    if set -q eza_run_on_cd
        _fish_eza_ls
    end
end

if command -q ls
    alias rls (command -v ls)
end
alias ls _fish_eza_ls

alias la '_fish_eza_ls -lbhHigUmuSa' # List all with details
alias lx '_fish_eza_ls -lbhHigUmuSa@' # List all, with additional file attributes
alias l _fish_eza_l # List files respecting .gitignore
alias ll _fish_eza_ll # Long listing format with all files and header
alias llm _fish_eza_llm # Long listing sorted by modification time
alias lt _fish_eza_lt # Tree view with 2-level depth limit
alias tree _fish_eza_tree # Tree view with unlimited depth
