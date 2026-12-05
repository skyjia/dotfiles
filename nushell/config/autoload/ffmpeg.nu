# Mirrors fish conf.d/ffmpeg.fish
use std/util "path add"

let ffmpeg_bin = ($env.HOMEBREW_PREFIX | path join "opt/ffmpeg-full/bin")
if ($ffmpeg_bin | path exists) {
    path add ($ffmpeg_bin)
}
