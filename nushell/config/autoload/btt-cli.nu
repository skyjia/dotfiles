# Mirrors fish conf.d/btt-cli.fish (BetterTouchTool CLI)
use std/util "path add"

if $nu.is-interactive {
    path add "/Applications/BetterTouchTool.app/Contents/SharedSupport/bin"
}
