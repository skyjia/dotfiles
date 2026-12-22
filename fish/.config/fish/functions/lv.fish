function lv --description "Launch LazyVim (omarchy-aligned, isolated via NVIM_APPNAME)"
    env NVIM_APPNAME=lazyvim nvim $argv
end
