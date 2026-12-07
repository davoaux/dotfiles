#!/usr/bin/env bash

set -euo pipefail

if ! type -p nix &>/dev/null; then
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install --diagnostic-endpoint=""
fi

if [[ ! -d ~/.dotfiles ]]; then
  git clone https://github.com/davoaux/dotfiles.git ~/.dotfiles
fi

git -C ~/.dotfiles config core.hooksPath .githooks

echo "Bootstrap complete. Run 'nix run ~/.dotfiles -- switch --flake ~/.dotfiles#$(hostname -s)' to finish setup"
