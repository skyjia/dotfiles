# Mirrors fish conf.d/rust.fish
use std/util "path add"

let cargo_bin = (
    if (($env.CARGO_HOME? | is-empty)) {
        $env.HOME | path join ".cargo/bin"
    } else {
        $env.CARGO_HOME | path join "bin"
    }
)
if ($cargo_bin | path exists) {
    path add ($cargo_bin)
}

# Rustup mirror
# https://rsproxy.cn/
$env.RUSTUP_DIST_SERVER = "https://rsproxy.cn"
$env.RUSTUP_UPDATE_ROOT = "https://rsproxy.cn/rustup"
