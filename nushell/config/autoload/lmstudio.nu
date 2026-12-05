# Mirrors fish conf.d/lmstudio.fish (LM Studio CLI: lms)
use std/util "path add"

let lms_bin = ($env.HOME | path join ".lmstudio/bin")
if ($lms_bin | path exists) {
    path add ($lms_bin)
}
