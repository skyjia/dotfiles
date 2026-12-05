# Mirrors fish conf.d/dsh.fish
# The dsh-tui profile hosts the DeepSeek Harness TUI plugin.
def dsh-tui [...args] { dsh --profile dsh-tui ...$args }
def dst [...args] { dsh --profile dsh-tui ...$args }
