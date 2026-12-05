# Mirrors fish conf.d/dotnet.fish
use std/util "path add"

# DOTNET_ROOT is set in 02-vars.nu; fall back to the Homebrew libexec path.
let dotnet_root = ($env.DOTNET_ROOT? | default ($env.HOMEBREW_PREFIX | path join "opt/dotnet/libexec"))
if ($dotnet_root | path exists) {
    path add ($dotnet_root)
    path add ($dotnet_root | path join "tools")
}
