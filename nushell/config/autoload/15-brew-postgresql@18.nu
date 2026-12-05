# Mirrors fish conf.d/15-brew-postgresql@18.fish
#   $ brew info postgresql@18
use std/util "path add"

let pg_bin = ($env.HOMEBREW_PREFIX | path join "opt/postgresql@18/bin")
if ($pg_bin | path exists) {
    path add ($pg_bin)
}
