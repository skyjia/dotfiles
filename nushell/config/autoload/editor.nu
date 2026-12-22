# Mirrors fish conf.d/nvim.fish (editor part)
$env.VISUAL = "nvim"
$env.EDITOR = "nvim"

def vim [...args] { nvim ...$args }
def vi [...args] { nvim ...$args }
def v [...args] { nvim ...$args }

# Mirrors fish functions/lv.fish (LazyVim via NVIM_APPNAME, isolated config/data)
def lv [...args] {
    $env.NVIM_APPNAME = "lazyvim"
    nvim ...$args
}
