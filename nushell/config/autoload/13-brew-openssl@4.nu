# Mirrors fish conf.d/13-brew-openssl@4.fish
use std/util "path add"

let openssl = ($env.HOMEBREW_PREFIX | path join "opt/openssl@4")
let openssl_bin = ($openssl | path join "bin")
if ($openssl_bin | path exists) {
    path add ($openssl_bin)
}

let pkgconfig = ($openssl | path join "lib/pkgconfig")
if ($pkgconfig | path exists) {
    # PKG_CONFIG_PATH is not auto-split by nushell (unlike PATH), so it may
    # arrive as a string from the environment or a list from an earlier config.
    let existing = ($env.PKG_CONFIG_PATH? | default "")
    let as_list = if ($existing | is-empty) {
        []
    } else if (($existing | describe) == "string") {
        $existing | split row (char esep)
    } else {
        $existing
    }
    $env.PKG_CONFIG_PATH = ([$pkgconfig] ++ $as_list)
}
