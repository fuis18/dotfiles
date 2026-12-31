#!/usr/bin/env zsh

# Manejo de errores
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Use sudo, need the root"
    exit 1
fi

USER_NAME=$(logname)
USER_HOME="/home/${USER_NAME}"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RESET='\033[0m'

echo ""
echo -e "${BLUE} =================================="
echo -e "${GREEN} ====== Updating the System ======="
echo -e "${BLUE} =================================="
echo -e "${RESET}"

pacman -Syu --noconfirm --needed

echo ""
echo -e "${BLUE} =================================="
echo -e "${GREEN} ========== Applications =========="
echo -e "${BLUE} =================================="
echo -e "${RESET}"

# browser
sudo -u "${USER_NAME}" bash -c 'paru -S google-chrome'

# notas
sudo -u "${USER_NAME}" bash -c 'paru -S obsidian-bin'

# ofimatica
sudo -u "${USER_NAME}" bash -c 'paru -S onlyoffice-bin'
pacman -S --needed --noconfirm libreoffice-fresh

# conexions
# pacman -S --noconfirm kdeconnect
sudo -u "${USER_NAME}" bash -c 'paru -S localsend-bin'
pacman -S --needed --noconfirm syncthing
pacman -S --needed --noconfirm rclone

# pdf lector
pacman -S --needed --noconfirm evince

# Redes
sudo -u "${USER_NAME}" bash -c 'paru -S zoom'
pacman -S --needed --noconfirm discord

# Edition
pacman -S --needed --noconfirm kdenlive
pacman -S --needed --noconfirm inkscape
pacman -S --needed --noconfirm obs-studio

sudo usermod -aG video ${USER_NAME}

echo ""
echo -e "${BLUE} =================================="
echo -e "${GREEN} ============ Keyboard ==========="
echo -e "${BLUE} =================================="
echo -e "${RESET}"

pacman -S --needed --noconfirm fcitx5 fcitx5-mozc fcitx5-configtool
pacman -S --needed --noconfirm fcitx5-gtk fcitx5-qt

echo ""
echo -e "${BLUE} =================================="
echo -e "${GREEN} ======== READY Personal 1 ========"
echo -e "${BLUE} =================================="
echo -e "${RESET}"
echo ""
echo ""
echo ""
