-- Rex config: keyboard shortcuts (rex.bind / rex.unbind) and settings (rex.set).
-- Most settings still live in Rex's Settings window; see rex.md.

-- Optionally pull in machine-local overrides from rex/local.lua (untracked).
-- pcall swallows the "module not found" error on machines without the file, so
-- the shared config stays portable. Loaded last, so it wins.
pcall(require, "local")
