# Rex setup

[Rex](https://www.superlogical.com/rex) is the terminal app (installed as the
`rex-app` cask). Its settings live in two places, and only one of them is a file
this repo can track. For the general repo layout and install steps, see the main
[README](README.md).

## Tracked: `rex/init.lua`

`./install.sh rex` symlinks `rex/` into `~/.config/rex`, where Rex reads
`init.lua`. It holds keyboard shortcuts (`rex.bind` / `rex.unbind`) and
settings (`rex.set`, which today only covers resume rules). The Rex docs say a
future version will move the general settings (font, theme, ...) into the same
`rex.set` interface. Once that lands, move the GUI settings below into
`init.lua`.

```lua
rex.bind("cmd+e", "pane.zoom")
rex.bind("shift+cmd+d", "pane.split", { direction = "down" })
rex.unbind("cmd+d")
```

After editing, check and apply it without restarting:

```sh
rex config check    # parses init.lua and lists what it found
rex config reload   # makes the running server read it again
```

A shortcut set in the app's Settings window wins over the same shortcut in
`init.lua`.

See the [config docs](https://www.superlogical.com/rex/docs/customize/config.md)
and the [Lua reference](https://www.superlogical.com/rex/docs/reference/lua.md).

## Not tracked: GUI settings

Everything changed in Rex's Settings window is saved in
`~/Library/Preferences/com.superlogical.rex.plist`. Rex has no export or import,
and the plist also holds per-machine state (window positions, update checks,
server routes, recent activity), so it isn't committed. Writing the values with
`defaults write` would depend on undocumented key names that can change in any
Rex update. On a new machine, set them by hand:

| Setting                      | Value                          | plist key (`Workspace.…`)        |
| ---------------------------- | ------------------------------ | -------------------------------- |
| Terminal font                | `JetBrainsMono Nerd Font`      | `terminalFontName`               |
| Font size                    | 17                             | `terminalFontPointSize`          |
| Ligatures                    | off                            | `terminalAllowsLigatures`        |
| Font smoothing               | on                             | `terminalFontSmoothing`          |
| Smooth scrolling             | on                             | `terminalSmoothScrolling`        |
| Color scheme                 | dark                           | `appearance`                     |
| Interface style              | follow the theme               | `interfaceStyle` = `useTheme`    |
| Dark theme                   | Kanagawa Wave (imported, below) | `darkThemeID`                   |
| Light theme                  | Merino Light (built in)        | `lightThemeID` = `merino-light`  |
| Tabs                         | vertical, sidebar on the left, collapsed | `tabStyle`, `sidebarPosition`, `sidebarCollapsed` |
| App icon                     | Shell                          | `appIcon` = `shell`              |

The font comes from `Brewfile.rex`, the same cask and family Ghostty uses. Pick
`JetBrainsMono Nerd Font`, not the `Mono` entry. The two draw text the same, but
`Mono` shrinks icons to one cell, which makes the Mitos file explorer icons tiny.

### Theme: Kanagawa Wave

The dark theme matches Ghostty's `theme = Kanagawa Wave` and Zed's theme. It's
imported from Ghostty's built-in theme file, so Ghostty has to be installed:

1. Settings → Themes → Import Theme, and pick
   `/Applications/Ghostty.app/Contents/Resources/ghostty/themes/Kanagawa Wave`.
2. Select it as the Dark Mode theme.

### Checking a machine

Compare a machine against the table:

```sh
defaults read com.superlogical.rex | grep -E 'Workspace\.(terminal|appearance|interfaceStyle|darkThemeID|lightThemeID|tabStyle|sidebar|appIcon)'
```

## Per-machine overrides

`init.lua` ends with `pcall(require, "local")`, the same trick as nvim. Put
machine-specific shortcuts in an untracked `rex/local.lua` (gitignored). It
loads last, so it wins. `pcall` also hides errors: a broken `local.lua` is
skipped silently, and `rex config check` shows its bindings missing rather than
an error. To see the error, temporarily change the line to `require("local")`
and run `rex config check`.
