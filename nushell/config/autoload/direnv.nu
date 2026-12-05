# Port of fish conf.d/direnv.fish, per the official cookbook recipe:
# https://www.nushell.sh/cookbook/direnv.html (requires Nu 0.117+)
# direnv has no nushell `hook` target, so activation rides on the PWD
# env-change hook instead.
if (command -v direnv | is-not-empty) {
    $env.config.hooks.env_change.PWD = ($env.config.hooks.env_change.PWD? | default []) ++ [{||
        if (which direnv | is-empty) { return }
        direnv export json | from json | default {} | load-env
    }]
}
