# Aggregator: installs EVERYTHING (nvim + helix + mitos + ghostty + rex + zed).
#   brew bundle --file ~/dev/dotfiles/Brewfile
#
# To set up only one tool, use its own file instead:
#   brew bundle --file ~/dev/dotfiles/Brewfile.nvim
#   brew bundle --file ~/dev/dotfiles/Brewfile.helix
#   brew bundle --file ~/dev/dotfiles/Brewfile.mitos
#   brew bundle --file ~/dev/dotfiles/Brewfile.ghostty
#   brew bundle --file ~/dev/dotfiles/Brewfile.rex
#   brew bundle --file ~/dev/dotfiles/Brewfile.zed
#
# Brewfiles are plain Ruby, so this just evaluates the per-tool files.
%w[Brewfile.nvim Brewfile.helix Brewfile.mitos Brewfile.ghostty Brewfile.rex Brewfile.zed].each do |f|
  path = File.join(File.dirname(__FILE__), f)
  instance_eval(File.read(path), path)
end
