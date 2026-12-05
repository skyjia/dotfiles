# Mirrors fish conf.d/cocoapods.fish
# https://guides.cocoapods.org/using/getting-started.html#sudo-less-installation
use std/util "path add"

$env.GEM_HOME = ($env.HOME | path join ".gem")
let gem_bin = ($env.GEM_HOME | path join "bin")
if ($gem_bin | path exists) {
    path add ($gem_bin)
}
