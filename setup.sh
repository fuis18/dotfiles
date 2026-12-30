#!/bin/bash

# Handle Errors
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Use sudo, need the root"
  exit 1
fi

sudo bash ./dotfiles/install/core.sh
sudo bash ./dotfiles/install/system.sh
sudo bash ./dotfiles/install/update.sh
