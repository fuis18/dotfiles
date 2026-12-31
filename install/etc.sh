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

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RESET='\033[0m'

echo ""
echo -e "${BLUE} =================================="
echo -e "${GREEN} =========  Login Manager ========="
echo -e "${BLUE} =================================="
echo -e "${RESET}"

pacman -S --needed --noconfirm cage greetd greetd-regreet

# Stock cage only; the optional patched fix (build/cage/build.sh)
# is enabled per-machine, never by default.

if id greeter &>/dev/null; then
  echo "✔ El usuario greeter ya existe. Continuando..."
  usermod -d /var/lib/greetd greeter
else
  useradd -r -s /usr/bin/nologin -d /var/lib/greetd -M greeter
fi

mkdir -p /var/lib/greetd/.config/hypr
mkdir -p /var/log/greetd
chown -R greeter:greeter /var/lib/greetd /var/log/greetd

echo ""
echo -e "${BLUE} ================================"
echo -e "${GREEN} =========== Copying ============"
echo -e "${BLUE} ================================"
echo -e "${RESET}"

cp -r "${DOTFILES}"/etc/. /etc/

chmod 644 /etc/greetd/config.toml
chmod +x /etc/greetd/start-greeter
systemctl enable greetd

echo ""
echo -e "${BLUE} ================================="
echo -e "${GREEN} =========== Lenguages ==========="
echo -e "${BLUE} ================================="
echo -e "${RESET}"

LOCALES=("de_DE.UTF-8" "en_US.UTF-8" "es_ES.UTF-8" "ja_JP.UTF-8")

for locale in "${LOCALES[@]}"; do
  sed -i "s/^#\s*${locale} UTF-8/${locale} UTF-8/" /etc/locale.gen
done

locale-gen

if grep -q '^LANG=' /etc/locale.conf 2>/dev/null; then
  sed -i 's/^LANG=.*/LANG=en_US.UTF-8/' /etc/locale.conf
else
  echo 'LANG=en_US.UTF-8' >/etc/locale.conf
fi
