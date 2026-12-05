# Mirrors fish conf.d/obsidian.fish (Obsidian CLI)
use std/util "path add"

let obsidian_dir = "/Applications/Obsidian.app/Contents/MacOS"
if ($obsidian_dir | path exists) {
    path add ($obsidian_dir)
}
