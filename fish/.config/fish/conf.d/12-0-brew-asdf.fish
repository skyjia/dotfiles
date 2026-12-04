# asdf shims: re-prepend unconditionally (fish_add_path --move) even when the
# shims dir is already in an inherited PATH, so they end up ahead of the
# /opt/homebrew/bin that 10-brew.fish just prepended. Skipping on mere
# presence left inherited shims behind brew (nested shells, zellij panes).
if test -z $ASDF_DATA_DIR
    set _asdf_shims "$HOME/.asdf/shims"
else
    set _asdf_shims "$ASDF_DATA_DIR/shims"
end

if test -d $_asdf_shims
    fish_add_path --prepend --move --path $_asdf_shims
end

set --erase _asdf_shims
