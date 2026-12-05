# Mirrors fish conf.d/fvm.fish
use std/util "path add"

let fvm_bin = ($env.HOME | path join "fvm/default/bin")
if ($fvm_bin | path exists) {
    path add ($fvm_bin)
}
