function _fish_eza_llm --wraps _fish_eza_ls --description "Long listing sorted by modification time"
    _fish_eza_ls --all --header --long --sort=modified $argv
end
