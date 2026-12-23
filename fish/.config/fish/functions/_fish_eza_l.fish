function _fish_eza_l --wraps _fish_eza_ls --description "List files respecting .gitignore"
    _fish_eza_ls --git-ignore $argv
end
