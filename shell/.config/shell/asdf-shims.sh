# Put asdf shims at the front of PATH (idempotent: strips any stale entry
# first, so an inherited copy behind brew/system dirs gets re-ordered).
# brew's node/ruby are transitive deps only; /usr/bin has macOS stubs.
# Sourced from env.sh (bash/zsh, every session) and zsh/.zprofile (login
# zsh: /etc/zprofile path_helper reorders PATH after .zshenv has run).
_asdf_shims_dir="${ASDF_DATA_DIR:-$HOME/.asdf}/shims"
if [ -d "$_asdf_shims_dir" ]; then
    # tr/grep/paste pipeline instead of IFS word-splitting: zsh does not split
    # $PATH when IFS=':' (SH_WORD_SPLIT off), which would silently leave a
    # stale duplicate behind. Empty segments (stray colons) are dropped too.
    _rest="$(printf '%s' "$PATH" | tr ':' '\n' | grep -vxF -e "$_asdf_shims_dir" -e '' | paste -sd: -)"
    if [ -n "$_rest" ]; then
        PATH="$_asdf_shims_dir:$_rest"
    else
        PATH="$_asdf_shims_dir"
    fi
    export PATH
    unset _rest
fi
unset _asdf_shims_dir
