# Mirrors fish conf.d/workbuddy.fish (CodeBuddy / WorkBuddy CLI)
use std/util "path add"

let cb_bin = ($env.HOME | path join ".codebuddy/bin")
if ($cb_bin | path exists) {
    path add ($cb_bin)
}
