# Mirrors fish conf.d/moonbit.fish
use std/util "path add"

let moonbit_bin = ($env.HOME | path join ".moon/bin")
if ($moonbit_bin | path exists) {
    path add ($moonbit_bin)
}

# Completions: only if the installed moon supports the nushell dialect
# (older releases print an error and exit non-zero).
if $nu.is-interactive and (command -v moon | is-not-empty) {
    let completion = (^moon shell-completion --shell nushell | complete)
    if ($completion.exit_code == 0) and (not ($completion.stdout | is-empty)) {
        $completion.stdout | save -f ($nu.data-dir | path join "vendor/autoload/moonbit.nu")
    }
}
