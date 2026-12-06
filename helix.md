# Helix setup

Everything Helix-specific lives here: the language servers `languages.toml` expects
on `PATH` and how to install them. For the general repo layout and install steps,
see the main [README](README.md).

## Dependencies

Unlike nvim (where Mason installs servers into its own data dir), Helix has **no
package manager** — it just looks for the server binaries on `PATH`. All of them
come from brew, so they don't depend on the active nvm Node version (a global
`npm i -g` lives under one nvm version and vanishes when you switch).

```sh
brew bundle --file ~/dev/dotfiles/Brewfile.helix
```

(The root `Brewfile` aggregates all the per-tool Brewfiles if you want
everything.)

| Server                        | Source                                                  | Used for                |
| ----------------------------- | ------------------------------------------------------- | ----------------------- |
| `typescript-language-server`  | `Brewfile.helix`                                        | js / ts / jsx / tsx     |
| `vscode-json-language-server`, `vscode-html-language-server`, `vscode-css-language-server` | `Brewfile.helix` (`vscode-langservers-extracted`) | json / html / css |
| `rust-analyzer`               | `rustup component add rust-analyzer` (see README)       | rust                    |
| `tombi`                       | `Brewfile.helix`                                        | toml                    |
| `gopls`                       | `Brewfile.helix`                                        | go                      |
| `golangci-lint-langserver`    | `Brewfile.helix` (with the `golangci-lint` it runs)     | go (lint)               |
| `dlv`                         | `Brewfile.helix` (`delve`)                              | go (debug adapter)      |

> **TypeScript comes from the project.** `typescript-language-server` uses the
> project's own `node_modules/typescript`. The brew formula pulls in brew's
> `typescript` 7, which is native and has no `tsserver.js` to fall back on. So
> JS/TS files in a folder without `typescript` installed get no TS server
> ("Could not find a valid TypeScript installation"). Every TS project has it.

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
