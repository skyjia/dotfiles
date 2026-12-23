function _fish_eza_lt --wraps _fish_eza_ls --description "Tree view with 2-level depth limit"
    _fish_eza_ls --tree --level=2 $argv
end
