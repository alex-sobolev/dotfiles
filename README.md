# dotfiles

My personal dotfiles — configs for Neovim, Helix, Mitos, Zed, Ghostty, and Rex.

This is a normal git repo: the config files live **right here** in the repo,
and are symlinked into `~/.config/` so each app finds them.

```
~/dev/dotfiles/
├── nvim/        ->  ~/.config/nvim
├── helix/       ->  ~/.config/helix
├── mitos/       ->  ~/.config/mitos
├── ghostty/     ->  ~/.config/ghostty
├── rex/         ->  ~/.config/rex
├── zed/         ->  ~/.config/zed
├── install.sh        (creates those symlinks; takes app names as args)
├── Brewfile          (aggregator: installs all of the below)
├── Brewfile.nvim     (nvim-only brew deps)
├── Brewfile.helix    (helix-only brew deps)
├── Brewfile.mitos    (mitos-only brew deps)
├── Brewfile.ghostty  (ghostty-only brew deps: the font)
├── Brewfile.rex      (rex-only brew deps: the font)
├── Brewfile.zed      (zed-only brew deps: the font)
├── .gitignore
├── README.md
├── nvim.md      (Neovim-specific docs: system deps, Mason packages, efm tools)
├── helix.md     (Helix-specific docs: language servers, themes)
├── mitos.md     (Mitos-specific docs: servers, eslint + prettier on save, upgrading)
└── rex.md       (Rex-specific docs: init.lua, GUI settings checklist, theme import)
```

## What's in here

| Tool        | Folder     | Notes                                              |
| ----------- | ---------- | -------------------------------------------------- |
| **Neovim**  | `nvim/`    | `lazy.nvim`; plugin versions pinned in `lazy-lock.json` — details in [nvim.md](nvim.md) |
| **Helix**   | `helix/`   | `config.toml`, `languages.toml`, custom `themes/` — details in [helix.md](helix.md) |
| **Mitos**   | `mitos/`   | Helix fork (`ms`); same layout as `helix/`, migrated to Mitos option names — details in [mitos.md](mitos.md) |
| **Zed**     | `zed/`     | `settings.json`, `keymap.json`; editor extensions auto-install via `auto_install_extensions` |
| **Ghostty** | `ghostty/` | terminal config (`config`)                         |
| **Rex**     | `rex/`     | `init.lua` (shortcuts); GUI settings aren't files, so they're a checklist — details in [rex.md](rex.md) |

## Setup on a new machine

```sh
git clone git@github.com:alex-sobolev/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
brew bundle         # installs ALL system deps (see "System dependencies" below)
./install.sh        # symlinks each folder into ~/.config (backs up anything already there)
```

Only want one tool? Each app has its own Brewfile, and `install.sh` takes app
names as arguments:

```sh
brew bundle --file Brewfile.nvim  && ./install.sh nvim      # just Neovim
brew bundle --file Brewfile.helix && ./install.sh helix     # just Helix
brew bundle --file Brewfile.mitos && ./install.sh mitos     # just Mitos
brew bundle --file Brewfile.ghostty && ./install.sh ghostty # just Ghostty (font)
brew bundle --file Brewfile.rex   && ./install.sh rex       # just Rex (font)
brew bundle --file Brewfile.zed   && ./install.sh zed       # just Zed (font)
```

## System dependencies

- **brew tools** — leaf CLI binaries the configs shell out to (`tree-sitter-cli`,
  `fzf`, `ripgrep`, `fd`, linters/formatters, …). They're split per tool:
  `Brewfile.nvim` (most of them), `Brewfile.helix`, `Brewfile.mitos`,
  `Brewfile.ghostty`, `Brewfile.rex`, `Brewfile.zed` — the root `Brewfile`
  just includes all six, so plain `brew bundle` still installs everything.
- **node / rust** — deliberately **not** in the Brewfile; install via your own
  version manager (`nvm`, `rustup`). Homebrew still installs its own `node` as a
  dependency of the Helix/Mitos language servers and `prettierd`. Those run on
  it, separately from nvm, which is why switching Node versions doesn't break
  them.

The full per-tool breakdown (what needs which binary and why) is nvim-specific —
see **[nvim.md](nvim.md)**.

### Terminal: Ghostty (install it yourself)

Ghostty is one of the two terminals these configs cover, but it's deliberately left out
of `brew bundle` so you can install it however you prefer:

```sh
brew install --cask ghostty        # via Homebrew
```

Or grab a build directly from <https://ghostty.org/download> and install it like
any other macOS app. Either way, the `ghostty/` config in this repo applies once
`./install.sh` has symlinked it into `~/.config/ghostty`.

The font it uses (`JetBrainsMono Nerd Font`) **is** in `Brewfile.ghostty`
(`cask "font-jetbrains-mono-nerd-font"`), so `brew bundle` installs it for you.

### Terminal: Rex (install it yourself)

Same deal as Ghostty — the app itself is left out of `brew bundle`:

```sh
brew install --cask rex-app        # via Homebrew
```

Or download it from <https://www.superlogical.com/rex>. The `rex/` config
(`init.lua`) applies once `./install.sh` has symlinked it into `~/.config/rex`.

Most Rex settings live in its Settings window, not in a file, so they can't be
symlinked. [rex.md](rex.md) has the checklist to set them by hand, and how to
import the Kanagawa Wave theme from Ghostty. Its font (`JetBrainsMono Nerd Font`,
the same as Ghostty's) comes from the same cask and is in `Brewfile.rex`.

### Editor: Zed (install it yourself)

Same deal as Ghostty — the app itself is left out of `brew bundle`:

```sh
brew install --cask zed            # via Homebrew
```

Or download it from <https://zed.dev/download>. The `zed/` config applies once
`./install.sh` has symlinked it into `~/.config/zed`.

Its font (`JetBrains Mono` — the plain one, *not* the Nerd Font variant Ghostty
uses) is in `Brewfile.zed`.

## Neovim

All nvim-specific docs live in **[nvim.md](nvim.md)**:

- system dependencies (brew tools, node/rust via version managers),
- the `:MasonInstall` package set for the configured LSP servers,
- the efm linter/formatter tools and where each comes from,
- the eslint LSP setup (local eslint resolution + `--fix` on save).

## Helix

All Helix-specific docs live in **[helix.md](helix.md)**:

- the language servers it expects on `PATH` (all from brew, so nvm Node switches
  don't break them),
- why there is no ESLint / Prettier setup (JS/TS linting lives in nvim).

## Mitos

All Mitos-specific docs live in **[mitos.md](mitos.md)**:

- the language servers (brew, plus two from brew's own npm) and the `tsc` vs
  `typescript-language-server` pin,
- the eslint setup (per-project eslint resolution + fix on save, which Helix
  can't do), on the same filetypes as nvim, JSON included,
- Prettier on save via `prettierd`, and `fixjson` for JSON (same filetypes and
  order as nvim),
- Tailwind and Emmet completion, and trailing-whitespace trimming on save,
- Nerd Font file icons in the file explorer, and what else the sidebar can and
  can't be configured to do,
- how its option names differ from Helix's, so `helix/` and `mitos/` can't share
  files,
- what to check after each `brew upgrade mitos` (0.x, with breaking changes).

## Zed

Two tracked files, both JSONC (comments and trailing commas are fine):

- **`zed/settings.json`** — editor settings. JS/TS format-on-save runs Prettier
  then applies ESLint fixes, driven by each project's own `eslint.config.js` /
  `.prettierrc.json` (same arrangement as the nvim and Mitos configs).
- **`zed/keymap.json`** — keybindings (`shift-enter` in the terminal, `ctrl-w`
  pane navigation in docks).

### Extensions

Zed extensions aren't brew packages — they're declared **in `settings.json`**
under `auto_install_extensions`, and Zed installs anything missing on launch. So
a fresh machine needs no extra step: clone, symlink, open Zed.

To add one, install it from the extensions UI (`cmd-shift-x`), then add its id to
that block so the next machine gets it too. Removing an entry does *not*
uninstall the extension — do that in the UI.

The active theme (`Kanagawa Wave - No Italics`) and icon theme
(`Material Icon Theme`) both come from extensions listed there, so don't drop
`kanagawa-themes` / `material-icon-theme` without changing `theme` / `icon_theme`
to match.

### What's not tracked

`~/.config/zed/prompts/` (the prompt-library database) is gitignored — it's a
per-machine binary store, not config. Everything else Zed writes at runtime
(extensions, language servers, session db) lives outside the config dir in
`~/Library/Application Support/Zed/`, so it never touches this repo.

## Daily use

It's just git — edit files in `~/dev/dotfiles` (or via `~/.config/…`, same files
through the symlinks), then:

```sh
cd ~/dev/dotfiles
git add -A
git commit -m "…"
git push
```

Pull changes on another machine with `git pull` — the symlinks mean the live
configs update automatically.

## Per-machine overrides

For settings that should differ between machines, keep the shared value here and
let the machine layer its own changes on top.

The usual trick is an **untracked** local file the app loads if present — but
that only works where the config format can express "load this, and carry on if
it's missing". Three of these six can:

- **Ghostty** — `config-file = ?local` (already in `ghostty/config`); just create
  an untracked `~/.config/ghostty/local`. The `?` makes it optional, and it's
  loaded last, so it wins.
- **Neovim** — `pcall(require, "local")` at the end of `init.lua` loads an
  untracked `nvim/lua/local.lua`; `pcall` swallows the error when it's absent.
  See [nvim.md](nvim.md#per-machine-overrides).
- **Rex** — the same `pcall(require, "local")` at the end of `rex/init.lua`
  loads an untracked `rex/local.lua`. This only covers `init.lua` (shortcuts);
  settings changed in Rex's Settings window are per-machine already. See
  [rex.md](rex.md#per-machine-overrides).

The other three have no include directive, so a gitignored `local` file would
simply never be read:

- **Helix** and **Mitos** — nothing available; `config.toml` is plain TOML with no
  include.
- **Zed** — `settings.json` can't include a file either, but it does have
  **settings profiles**: named override bundles that live in the shared config
  and are switched on per machine via `settings profile selector: toggle`.

  ```json
  "settings_profiles": {
    "big-display": {
      "buffer_font_size": 18,      // shared default: 17
      "ui_font_size": 17,          // shared default: 16
      "agent_ui_font_size": 17,    // shared default: 16
      "agent_buffer_font_size": 17 // shared default: 16
    }
  }
  ```

  Set all four together — the shared config isn't uniform (editor text is 17,
  UI and agent panels are 16), so bumping only `buffer_font_size` leaves the
  interface out of step with the text.

  Both machines keep identical tracked config and `git status` stays clean.
  Zed describes profiles as *temporarily* applied, so confirm the toggle
  survives a restart before relying on it for something permanent.

For Helix and Mitos, or for Zed if profiles don't stick, the fallback is an
uncommitted local edit — change the value and skip that hunk with `git add -p`.
It works, but the file stays permanently dirty on that machine and `git pull`
will refuse to merge upstream changes to it until you stash, so prefer a profile
where one will do.

## License

[MIT](LICENSE) — free to use, copy, and adapt.
