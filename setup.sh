#!/bin/bash

# Handle Errors
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Use sudo, need the root"
  exit 1
fi

USER_NAME=$(logname)
USER_HOME="/home/${USER_NAME}"
DOTFILES="${USER_HOME}/dotfiles"

bash "${DOTFILES}/install/core.sh"
bash "${DOTFILES}/install/etc.sh"
bash "${DOTFILES}/install/system.sh"
bash "${DOTFILES}/install/update.sh"
