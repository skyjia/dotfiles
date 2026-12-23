function _fish_eza_tree --wraps _fish_eza_ls --description "Tree view with unlimited depth"
    _fish_eza_ls --tree $argv
end
