#!/usr/bin/env zsh

# Handle Errors
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Use sudo, need the root"
    exit 1
fi

USER_NAME=$(logname)
USER_HOME="/home/${USER_NAME}"
DOTFILES="${USER_HOME}/dotfiles"

USER_ID=$(id -u "${USER_NAME}")

sudo -u "${USER_NAME}" env HOME="${USER_HOME}" XDG_RUNTIME_DIR="/run/user/${USER_ID}" \
  zsh "${DOTFILES}/install/normal.sh"
zsh "${DOTFILES}/install/personal-1.sh"
zsh "${DOTFILES}/install/personal-2.sh"
