# Mirrors fish conf.d/android.fish
use std/util "path add"

$env.ANDROID_HOME = ($env.HOME | path join "Library/Android/sdk")
if ($env.ANDROID_HOME | path exists) {
    path add ($env.ANDROID_HOME | path join "platform-tools")
    path add ($env.ANDROID_HOME | path join "cmdline-tools/latest/bin")
}
