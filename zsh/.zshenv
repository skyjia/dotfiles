# Set up the Zsh environment
# Load POSIX-compatible shared environment (also used by bash)
[[ -r ${HOME}/.config/shell/env.sh ]] && source ${HOME}/.config/shell/env.sh

# Mark shared env as loaded to avoid duplicate loading
export _SHELL_ENV_LOADED=1
