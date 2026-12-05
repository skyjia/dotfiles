# Mirrors fish conf.d/zoxide.fish
# Same vendor-autoload pattern as starship.nu: generate the init script into
# the vendor autoload dir; nushell loads it at the next startup (defs from a
# piped `source` would not persist).
if $nu.is-interactive and (command -v zoxide | is-not-empty) {
    zoxide init nushell | save -f ($nu.data-dir | path join "vendor/autoload/zoxide.nu")
}
