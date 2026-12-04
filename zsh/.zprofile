# echo "loading .zprofile"
# echo "loading .zprofile" >> ~/dotfiles/logs/zsh.log

if [ -f ~/.zprofile_secure.sh ]; then
    # shellcheck disable=SC1090
    source ~/.zprofile_secure.sh
fi

# Re-run after /etc/zprofile: path_helper reorders PATH and pushes the asdf
# shims below /usr/bin (which holds ruby/java stubs). Idempotent.
if [ -f "$HOME/.config/shell/asdf-shims.sh" ]; then
    # shellcheck disable=SC1090
    source "$HOME/.config/shell/asdf-shims.sh"
fi
