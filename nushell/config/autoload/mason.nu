# Mirrors fish conf.d/mason.fish
use std/util "path add"

let mason_bin = ($env.HOME | path join ".local/share/nvim/mason/bin")
if ($mason_bin | path exists) {
    path add ($mason_bin)
}
