# Mitos setup

[Mitos](https://mitos.computer) is a fork of Helix (binary: `ms`). Its config in
`mitos/` started as a migrated copy of `helix/`, and it uses the same language
servers. For the general repo layout and install steps, see the main
[README](README.md).

## Dependencies

Mitos has no package manager and looks for server binaries on `PATH`. None of
them live under nvm, so a Node version switch can't remove them (a global
`npm i -g` lives under one nvm version and vanishes when you switch):

```sh
brew bundle --file ~/dev/dotfiles/Brewfile.mitos
# not on brew: install with brew's own npm, which also lands in /opt/homebrew
/opt/homebrew/opt/node/bin/npm i -g @olrtg/emmet-language-server fixjson
rustup component add rust-analyzer
```

(The root `Brewfile` aggregates all the per-tool Brewfiles if you want
everything.)

| Tool                            | Source                          | Used for                                  |
| ------------------------------- | ------------------------------- | ----------------------------------------- |
| `typescript-language-server`    | brew                            | js / ts / jsx / tsx                       |
| `vscode-eslint-language-server` | brew (`vscode-langservers-extracted`) | eslint: js / ts / jsx / tsx / json / jsonc / vue / svelte / astro |
| `vscode-json-language-server`, `vscode-css-language-server`, `vscode-html-language-server` | brew (`vscode-langservers-extracted`) | json / css / scss / html |
| `tailwindcss-language-server`   | brew                            | Tailwind classes: js / ts / jsx / tsx / vue / svelte |
| `emmet-language-server`         | brew's npm                      | Emmet: js / ts / jsx / tsx / css / scss / vue / svelte |
| `prettierd`                     | brew                            | format: js / ts / css / html / markdown / vue / svelte / jsonc |
| `fixjson`                       | brew's npm                      | format: json                              |
| `tombi`, `gopls`, `golangci-lint-langserver`, `dlv` | brew      | toml / go (same as Helix)                 |
| `rust-analyzer`                 | rustup                          | rust                                      |

The server sets per filetype mirror nvim's (`nvim/lua/servers/`).

> **TypeScript comes from the project.** `typescript-language-server` uses the
> project's own `node_modules/typescript`. The brew formula pulls in brew's
> `typescript` 7, which is native and has no `tsserver.js` to fall back on. So
> JS/TS files in a folder without `typescript` installed get no TS server
> ("Could not find a valid TypeScript installation"). Every TS project has it,
> and eslint and prettierd still work there.

> **`tsc` vs typescript-language-server:** for js / ts / jsx / tsx, Mitos
> prefers `tsc --lsp`, and brew's `tsc` 7 has it. But it type-checks with
> TypeScript 7 whatever the project uses, so `mitos/languages.toml` pins
> `typescript-language-server`, which uses the project's version.

Verify everything is found (run it inside a JS project to see eslint, since it
only starts where there's an eslint config):

```sh
ms --health typescript --summary
ms --health json --summary
ms --health css --summary
ms --health rust --summary
ms --health go --summary
ms --health toml --summary
```

`--health` with no argument also validates `config.toml`. An unknown key or
value shows up as "Configuration file malformed".

## ESLint: per-project server + fix on save

Unlike Helix, Mitos can run LSP code actions on save, so this works the way it
does in nvim. It's configured in [`mitos/languages.toml`](mitos/languages.toml)
and uses `vscode-eslint-language-server`, on the same filetypes as nvim: js / ts /
jsx / tsx / json / jsonc / vue / svelte / astro. JSON is included for rules like
i18n-json's sorted keys.

- **Per-project eslint**: the server starts only when the LSP root (the
  outermost `package.json` folder) has an `eslint.config.*` or `.eslintrc*`
  (`required-root-patterns`). It resolves each project's local `eslint` and
  config from `node_modules`. In other projects it doesn't start, and saves are
  unchanged.
- **Fix on save**: those filetypes set
  `code-actions-on-save = ["source.fixAll.eslint"]`, so every `:w` applies
  eslint's fixes before writing. A slow or failed fix doesn't block the save.
- **Which folder is checked**: nvim looks for the eslint config upward from the
  file. Mitos checks one folder, the file's LSP root:
  - js / ts: the outermost `package.json` folder.
  - json / jsonc: the outermost folder with an eslint config (`roots` in
    `languages.toml`). Without this, json has no root markers and falls back to
    the git root. In a repo like `backend/` + `web/` (eslint config and
    `package.json` only in `web/`), eslint then started for `web/**/*.ts` but
    never for `web/**/en.json`: no squiggles, no sorting on save.
  - Still not covered: a monorepo whose root has a `package.json` but no eslint
    config, with configs only in the packages. eslint doesn't start for js / ts
    there.
- **Save vs `:format`**: eslint fixes run on `:w` (`code-actions-on-save`).
  `:format` only runs the formatter. nvim has no separate format key either.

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
`--config-precedence=prefer-file`.

JSON files are handled like this:

- **json** uses `fixjson`, as in nvim. It also fixes trailing commas.
- **jsonc** (Mitos puts `tsconfig*.json`, `.eslintrc.json` and `.vscode/*.json`
  here) uses prettierd, because `fixjson` deletes comments. nvim does the same,
  with the same jsonc file list.
- **The json server's own formatter is off** (`except-features = ["format"]`).
  It strips the final newline, and Mitos would fall back to it if the formatter
  failed.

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

## Tailwind, Emmet and trailing whitespace

- **Tailwind** (`tailwindcss-ls`) runs alongside ts-ls in js / ts / jsx / tsx /
  vue / svelte, as in nvim, and completes classes inside `className`. In
  projects without Tailwind it starts but does nothing. Mitos filters
  completions by the text after the last `-`, so typing `bg-re` filters on `re`.
  Keep typing to narrow the list.
- **Emmet** (`emmet-language-server`) offers abbreviations as completions
  (`m10` gives `margin: 10px;` in CSS) in js / ts / jsx / tsx / css / scss / vue /
  svelte, the same filetypes as nvim.
- **Trailing whitespace** is trimmed on every save
  (`[editor.files.save] trim-trailing-whitespace` in `config.toml`), like
  `mini.trailspace` in nvim.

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

## File explorer icons

`[editor] icons = true` turns on Nerd Font icons in the file explorer sidebar
(`Ctrl-e`), the pickers and the status line. The glyphs need a Nerd Font in the
terminal. Rex uses `JetBrainsMono Nerd Font` from `Brewfile.rex` (see
[rex.md](rex.md)).

The setting also changes how the sidebar handles long names. With icons off, a
row too long for the panel is trimmed from its left edge, indentation included,
so it falls out of line with its siblings. With icons on, the indent and icon
stay in place and only the name is shortened with a leading `…`. To see full
names, widen the sidebar with `Ctrl-w r`, then `l`, then `Enter`. There is no
config key for its width.

Mitos 0.3.0 has no settings for anything else about the sidebar: no tree
guide lines, no dimming of ignored files, no merging of single-child folders,
no theme scopes of its own. `[editor.file-explorer]` only filters which files
are listed. For example, `git-ignore = true` hides `target/` instead of
dimming it.
