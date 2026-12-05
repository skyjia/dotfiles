# Mirrors fish conf.d/karabiner.fish
# https://karabiner-elements.pqrs.org/docs/manual/misc/command-line-interface/
const kcli = "/Library/Application Support/org.pqrs/Karabiner-Elements/bin/karabiner_cli"
const personal_profile = "Sky"
const clean_profile = "Default Clean"

def karabiner_cli [...args] { run-external $kcli -- ...$args }
def karabiner_current_profile [] { run-external $kcli -- --show-current-profile-name }
def karabiner_profiles [] { run-external $kcli -- --list-profile-names }
def karabiner_profile_personal [] { run-external $kcli -- --select-profile $personal_profile }
def karabiner_profile_clean [] { run-external $kcli -- --select-profile $clean_profile }
