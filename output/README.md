# mise

mise (mise-en-place) is a polyglot dev-tool version manager, environment
manager and task runner by Jeff Dickey.

- `mise use node@22` pins a tool version for the current project (mise.toml).
- `mise activate bash|zsh|fish` puts the right versions on PATH as you cd.
- `mise run <task>` runs project tasks; `[env]` sets per-directory variables.

This package ships upstream's own release binary with its man page
(`man mise`) and bash, zsh and fish completions. It uses the same package name
and paths as upstream's apt repository (mise.jdx.dev/deb), so it upgrades that
package in place. Like upstream's .deb it installs
/usr/lib/mise/mise-self-update-instructions.toml, which turns
`mise self-update` off: updates come through apt.

mise sends no analytics. `mise version` / `mise --version` check
mise.jdx.dev/releases.tsv at most once a day for a newer mise; set
`MISE_DISABLE_UPDATE_WARNING=true` to stop that. `MISE_OFFLINE=true` blocks every
HTTP request.

- Upstream: https://github.com/jdx/mise
- Documentation: https://mise.jdx.dev
- Packaging: https://github.com/dariogriffo/mise-debian
- Repository: https://deb.griffo.io
