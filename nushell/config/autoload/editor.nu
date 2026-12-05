# Mirrors fish conf.d/nvim.fish (editor part)
$env.VISUAL = "nvim"
$env.EDITOR = "nvim"

def vim [...args] { nvim ...$args }
def vi [...args] { nvim ...$args }
def v [...args] { nvim ...$args }
