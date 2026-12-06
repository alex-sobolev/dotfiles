# Mitos setup

[Mitos](https://mitos.computer) is a fork of Helix (binary: `ms`). Its config in
`mitos/` started as a migrated copy of `helix/`, and it uses the same language
servers. For the general repo layout and install steps, see the main
[README](README.md).

## Dependencies

### Via brew

Mitos itself is in `Brewfile.mitos`, with the same brew language servers and
debug adapter as Helix, plus `prettierd` for format on save (the root
`Brewfile` aggregates all the per-tool Brewfiles if you want everything):

```sh
brew bundle --file ~/dev/dotfiles/Brewfile.mitos
```

### Language servers (global npm installs)

Same as Helix: Mitos has no package manager and looks for server binaries on
`PATH`. Install the npm servers as described in
[helix.md](helix.md#language-servers-global-npm-installs), including the nvm
gotcha. `rust-analyzer` comes from `rustup component add rust-analyzer`.

> **`tsc` gotcha:** for js / ts / jsx / tsx, Mitos tries `tsc --lsp` before
> `typescript-language-server`. Only TypeScript 7+ has `--lsp`, so with the
> global `typescript` 6.x from npm, Mitos would pick `tsc`, fail to start it, and
> leave JS/TS without a server. `mitos/languages.toml` pins
> `typescript-language-server` for those four languages. Remove it from the pin
> to switch to `tsc` once the global TypeScript is 7+.

Verify everything is found:

```sh
ms --health typescript --summary
ms --health rust --summary
ms --health go --summary
ms --health toml --summary
```

`--health` with no argument also validates `config.toml`. An unknown key or
value shows up as "Configuration file malformed".

## ESLint: per-project server + fix on save

Unlike Helix, Mitos can run LSP code actions on save, so this works the way it
does in nvim. It's configured in [`mitos/languages.toml`](mitos/languages.toml)
and uses `vscode-eslint-language-server` (from the npm install above):

- **Per-project eslint**: the server starts only when the LSP root (the
  outermost `package.json` folder) has an `eslint.config.*` or `.eslintrc*`
  (`required-root-patterns`). It resolves each project's local `eslint` and
  config from `node_modules`. In other projects it doesn't start, and saves are
  unchanged.
- **Fix on save**: js / ts / jsx / tsx set
  `code-actions-on-save = ["source.fixAll.eslint"]`, so every `:w` applies
  eslint's fixes before writing. A slow or failed fix doesn't block the save.

Two Mitos quirks the config works around:

- **Server order matters.** `code-actions-on-save` goes only to the *first*
  server in `language-servers` that has code actions. `typescript-language-server`
  ignores `source.fixAll.eslint`, so `vscode-eslint-language-server` is listed
  first. Hover, go-to-definition, completion and the rest still come from ts-ls,
  since eslint doesn't provide them.
- **The built-in server config is incomplete.** The server reads
  `experimental.useFlatConfig` and `codeActionOnSave.*` without defaults.
  Without them, diagnostics fail with "Cannot read properties of undefined
  (reading 'useFlatConfig')", and the fix-all action crashes too. The config
  restates the whole `config` table with both set.

TypeScript files lint only if the project's eslint config handles them (for
example with `typescript-eslint`), as in nvim. To check it's working, open a
file with a fixable error and run `:w`. The eslint server's errors are in
`~/.cache/mitos/mitos.log`.

## Prettier: format on save

Prettier runs through `prettierd` (from `Brewfile.mitos`) as the `formatter`
for js / ts / jsx / tsx / css / html / markdown / svelte / vue. Those are the
filetypes nvim's efm runs `prettier_d` on, with the same
`--config-precedence=prefer-file`. JSON keeps Mitos's built-in formatting (nvim
uses `fixjson` there).

On `:w`, the order is eslint fixes, then prettierd, then the write. That's the
same order as nvim (`LspEslintFixAll`, then efm).

- **Per-project prettier**: prettierd uses the project's local `prettier` from
  `node_modules` and its config. Without a config it falls back to Prettier's
  defaults, as nvim does.
- **ts-ls never formats**: by default Mitos formats JS/TS on save with
  typescript-language-server's built-in formatter, which can fight Prettier's
  style. A configured `formatter` takes precedence, but if prettierd is missing
  or fails, Mitos silently falls back to ts-ls. So ts-ls is listed with
  `except-features = ["format"]`, and a failed prettierd leaves the file as
  typed, as in nvim.
- **brew, not npm or Mason**: the Homebrew `prettierd` runs on Homebrew's
  `node`, so nvm version switches don't remove it. nvim's Mason copy isn't on
  `PATH`, and pointing at it would make Mitos depend on nvim.

The args use `%{file_path_absolute}`, which Mitos fills in with the buffer's
path. prettierd needs the path to pick the parser and find the project config.
If prettierd fails or times out (20s by default), the file is still saved
without formatting.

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
