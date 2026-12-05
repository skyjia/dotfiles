# Mirrors fish conf.d/golang.fish
# Static paths (same values env.sh uses) instead of fish's `brew --prefix`
# caching trick — no subprocess needed.
use std/util "path add"

let go_root = ($env.HOMEBREW_PREFIX | path join "opt/go/libexec")
if ($go_root | path exists) {
    $env.GOROOT = $go_root
    path add ($go_root | path join "bin")
}

let gopath_bin = ($env.GOPATH | path join "bin")
if ($gopath_bin | path exists) {
    path add ($gopath_bin)
}
