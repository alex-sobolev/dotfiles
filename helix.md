# Helix setup

Everything Helix-specific lives here: the language servers `languages.toml` expects
on `PATH` and how to install them. For the general repo layout and install steps,
see the main [README](README.md).

## Dependencies

Unlike nvim (where Mason installs servers into its own data dir), Helix has **no
package manager** — it just looks for the server binaries on `PATH`. So the
JS/TS-related servers must be installed globally with npm.

### Via brew

Helix itself is in `Brewfile.helix` (the root `Brewfile` aggregates all the
per-tool Brewfiles if you want everything):

```sh
brew bundle --file ~/dev/dotfiles/Brewfile.helix
```

### Language servers (global npm installs)

You need Node on `PATH` first (installed via `nvm`, see the README). Then:

```sh
npm i -g typescript typescript-language-server vscode-langservers-extracted
```

| Package                       | Provides                                                | Used for                |
| ----------------------------- | ------------------------------------------------------- | ----------------------- |
| `typescript-language-server`  | `typescript-language-server`                            | js / ts / jsx / tsx     |
| `typescript`                  | `tsserver` (required by typescript-language-server)     | js / ts / jsx / tsx     |
| `vscode-langservers-extracted`| `vscode-json-language-server`, `vscode-html-language-server`, `vscode-css-language-server` | json / html / css |

| Server (other languages)      | Source                                                  | Used for                |
| ----------------------------- | ------------------------------------------------------- | ----------------------- |
| `rust-analyzer`               | `rustup component add rust-analyzer` (see README)       | rust                    |
| `tombi`                       | `Brewfile.helix`                                        | toml                    |
| `gopls`                       | `Brewfile.helix`                                        | go                      |
| `golangci-lint-langserver`    | `Brewfile.helix` (with the `golangci-lint` it runs)     | go (lint)               |
| `dlv`                         | `Brewfile.helix` (`delve`)                              | go (debug adapter)      |

> **nvm gotcha:** a global `npm i -g` lives under the *active* Node version
> (`~/.nvm/versions/node/vX.Y.Z/bin`). If you switch the default Node version with
> nvm, the binaries vanish from `PATH` — re-run the `npm i -g …` line above under
> the new version.

Verify everything is found:

```sh
hx --health javascript
hx --health typescript
hx --health json
```

Each should show ✓ for its server binaries.

## ESLint / Prettier: not configured

Helix has no ESLint or Prettier setup. JS/TS linting and fix-on-save live in
nvim (see [nvim.md](nvim.md)). `helix/languages.toml` only tunes
`typescript-language-server` inlay hints, with Helix's default formatting.

An earlier setup ran `eslint --fix` on save through the eslint server's LSP
formatting, with Prettier for JSON/HTML/Astro/Vue/Svelte. It was removed in
`0078524`. `git show ca60560` has it if you want it back.

## Theme

Custom `-noitalic` variants of five built-in themes live in `helix/themes/`:
`kanagawa` (the active one), `ayu_mirage`, `catppuccin_macchiato`,
`jetbrains_dark` and `tokyonight_storm`. Each `inherits` its base theme and is
picked up once `./install.sh` symlinks `helix/` into `~/.config/helix`.
