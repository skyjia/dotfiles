# Shared asdf runtime track definitions, used by check-tools-version.nu
# (report-only) and upgrade-runtimes.nu (install/promote/prune).
#
# promote=false on truffleruby: new versions get installed but the primary
# (user) version must stay the official CRuby.
# java regex requires a digit right after the prefix, which excludes the
# 'adoptopenjdk-jre-*' variants that 'asdf latest java adoptopenjdk-' returns.
export const tracks = [
    {tool: "java",   regex: '^adoptopenjdk-\d+\..*LTS$',             promote: true}  # e.g. adoptopenjdk-25.0.5+100000002.0.LTS
    {tool: "nodejs", regex: '^\d+\.\d+\.\d+$',                       promote: true}  # e.g. 26.14.0
    {tool: "ruby",   regex: '^\d+\.\d+\.\d+$',                       promote: true}  # official (CRuby) only, e.g. 4.0.10
    {tool: "ruby",   regex: '^truffleruby\+graalvm-\d+\.\d+\.\d+$',  promote: false} # e.g. truffleruby+graalvm-40.1.1
]
