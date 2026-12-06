# Mitos setup

[Mitos](https://mitos.computer) is a fork of Helix (binary: `ms`). Its config in
`mitos/` started as a migrated copy of `helix/`, and it uses the same language
servers. For the general repo layout and install steps, see the main
[README](README.md).

## Dependencies

### Via brew

Mitos itself is in `Brewfile.mitos`, with the same brew language servers and
debug adapter as Helix (the root `Brewfile` aggregates all the per-tool
Brewfiles if you want everything):

```sh
brew bundle --file ~/dev/dotfiles/Brewfile.mitos
```

### Language servers (global npm installs)

Same as Helix: Mitos has no package manager and looks for server binaries on
`PATH`. Install the npm servers as described in
[helix.md](helix.md#language-servers-global-npm-installs), including the nvm
gotcha. `rust-analyzer` comes from `rustup component add rust-analyzer`. There's
no ESLint / Prettier setup either, same as
[Helix](helix.md#eslint--prettier-not-configured).

> **`tsc` gotcha:** for js / ts / jsx / tsx, Mitos tries `tsc --lsp` before
> `typescript-language-server`. Only TypeScript 7+ has `--lsp`, so with the
> global `typescript` 6.x from npm, Mitos would pick `tsc`, fail to start it, and
> leave JS/TS without a server. `mitos/languages.toml` pins
> `typescript-language-server` for those four languages. Remove that pin to
> switch to `tsc` once the global TypeScript is 7+.

Verify everything is found:

```sh
ms --health typescript --summary
ms --health rust --summary
ms --health go --summary
ms --health toml --summary
```

`--health` with no argument also validates `config.toml`. An unknown key or
value shows up as "Configuration file malformed".

## Differences from the Helix config

Mitos renamed most `[editor]` options and some statusline elements and
commands, so `helix/` and `mitos/` can't share files. Helix rejects the new
names, and Mitos rejects some old ones.

| Helix                                | Mitos                                     |
| ------------------------------------ | ----------------------------------------- |
| `mouse = true`                       | `[editor.mouse] enable = true`            |
| `cursorline = true`                  | `[editor.cursor] highlight-line = true`   |
| `color-modes = true`                 | `[editor.statusline.mode] color = true`   |
| `bufferline = "multiple"`            | `[editor.bufferline] show = "multiple"`   |
| `completion-timeout = 5`             | `[editor.completion] trigger-delay = 5`   |
| `default-yank-register = "+"`        | `[editor.clipboard] default-yank-register`|
| `[editor.cursor-shape]`              | `[editor.cursor.shape]`                   |
| `[editor.inline-diagnostics]`        | `[editor.diagnostics.inline]`             |
| `end-of-line-diagnostics = "hint"`   | `[editor.diagnostics.end-of-line] severity` |
| `[editor.lsp] display-inlay-hints`   | `[editor.lsp.inlay-hints] enable`         |
| statusline `"version-control"`       | statusline `"branch"`                     |
| `:toggle lsp.display-inlay-hints`    | `:toggle lsp.inlay-hints.enable`          |
| ts-ls `hostInfo = "helix"`           | ts-ls `hostInfo = "mitos"`                |

Mitos never reads `~/.config/helix`. A setting changed in one editor has to be
changed in the other by hand.

## Upgrading

Mitos is 0.x and makes breaking changes in most releases (renamed commands,
moved default bindings). After `brew upgrade mitos`:

1. Read the "Breaking changes" section of the
   [changelog](https://github.com/mitos-editor/mitos/blob/main/CHANGELOG.md).
2. Preview renamed settings without touching the file:

   ```sh
   ms --migrate-config ~/.config/mitos/config.toml --stdout
   ```

   The migrator only renames settings. It doesn't rewrite command names in
   keybindings or `:toggle` paths, and it doesn't fix statusline elements. Fix
   those by hand.
3. Run `ms --health` to confirm the config loads.

The in-app `:config-migrate` rewrites the file in place, following the symlink
into this repo, and leaves a `config.toml.bak` next to it. Delete the `.bak`
rather than committing it.

## Theme

The same custom `-noitalic` themes as Helix live in `mitos/themes/`. Each one
inherits a theme bundled with Mitos and is picked up once `./install.sh`
symlinks `mitos/` into `~/.config/mitos`.
