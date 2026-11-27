# Set up the Zsh environment
# Load shared environment if not already loaded by .zshenv
if [[ -z "$_SHELL_ENV_LOADED" && -r ${HOME}/.config/shell/env.sh ]]; then
    source ${HOME}/.config/shell/env.sh
    export _SHELL_ENV_LOADED=1
fi
