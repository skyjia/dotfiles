#!/usr/bin/env nu
# Upgrade asdf-managed runtimes: check updates, install, promote (asdf set -u)
# and — after one confirmation — remove the superseded versions.
#
# Track definitions are shared with check-tools-version.nu via tool-specs.nu.
# truffleruby is installed but never promoted; the primary ruby stays CRuby.
#
# Failing externals do not abort a nu script; each step checks LAST_EXIT_CODE.

use tool-specs.nu *

def get_installed_versions [tool: string, regex: string] {
    asdf list $tool
    | lines
    | str trim
    | str replace -r '^\s*\*\s*' ''
    | where $it =~ $regex
}

def get_latest_version [tool: string, regex: string] {
    asdf list all $tool
    | lines
    | where $it =~ $regex
    | last
}

def get_current_version [tool: string] {
    # '*' marker line in `asdf list <tool>`
    asdf list $tool | lines | str trim | where ($it | str starts-with "*") | first | str replace -r '^\*\s*' ''
}

print $"(ansi yellow_bold)Upgrading asdf runtimes \(java / nodejs / ruby / truffleruby\)...(ansi reset)"
print ""

mut stale = []      # records: {tool, version, why}
mut actions = []    # summary rows

for track in $tracks {
    let tool = $track.tool
    let installed = (get_installed_versions $tool $track.regex)
    let latest = (get_latest_version $tool $track.regex)
    let current = (get_current_version $tool)

    if ($latest | is-empty) {
        print $"❌ ($tool): upstream list empty or nothing matches ($track.regex) — skipped \(plugin may need update\)."
        continue
    }

    # Install the latest version when missing.
    if (not ($latest in $installed)) {
        print $"📦 ($tool): installing ($latest) ..."
        asdf install $tool $latest
        if ($env.LAST_EXIT_CODE | default 0) != 0 {
            print $"❌ ($tool): install of ($latest) failed — track skipped."
            continue
        }
    }

    if $track.promote {
        # Promote to the user-wide primary version.
        if $current != $latest {
            print $"⬆️  ($tool): set -u ($latest) \(was: ($current)\)"
            asdf set -u $tool $latest
            if ($env.LAST_EXIT_CODE | default 0) != 0 {
                print $"❌ ($tool): promotion failed."
                continue
            }
            if (not ($current | is-empty)) and ($current =~ $track.regex) {
                $stale = ($stale | append {tool: $tool, version: $current, why: "replaced primary"})
            }
        }
    } else {
        # Install-only track (truffleruby): versions other than latest are superseded.
        for v in ($installed | where $it != $latest) {
            $stale = ($stale | append {tool: $tool, version: $v, why: "superseded (install-only track)"})
        }
    }

    let ok = ($latest in $installed) and (($current == $latest) or (not $track.promote))
    $actions = ($actions | append {tool: $tool, mode: (if $track.promote { "promote" } else { "install-only" }), latest: $latest, status: (if $ok { "✅" } else { "⚠️" })})
}

print ""
print "Summary:"
$actions | table | print
print ""

# Prune superseded versions behind one confirmation.
if ($stale | is-empty) {
    print "✅ No superseded versions to remove."
} else {
    print "Versions pending removal:"
    for s in $stale {
        print $"  • ($s.tool) ($s.version)  [($s.why)]"
    }
    print "Remove these versions? [y/N]"
    let answer = (input)
    if (($answer | str trim | str lowercase) == "y") {
        for s in $stale {
            print $"🗑  asdf uninstall ($s.tool) ($s.version)"
            asdf uninstall $s.tool $s.version
        }
    } else {
        print "Kept (nothing removed)."
    }
}

print ""
print $"(ansi yellow_bold)Reminders:(ansi reset)"
print "- asdf/.tool-versions changed via `asdf set -u` (symlinked) — review `git diff` and commit."
print "- nodejs: asdf-nodejs reinstalled global npm packages from ~/.default-npm-packages on new installs."
print "- java: JAVA_HOME updates in NEW shells (env.sh set-java-home)."
print "- ruby: gems are NOT migrated between rubies (no committed gem manifest)."
print "- verify: just update-asdf (check-tools-version.nu)"
