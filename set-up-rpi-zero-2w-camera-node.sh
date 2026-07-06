#!/usr/bin/env bash
set -euo pipefail

GITHUB_SSH_URL="https://github.com/settings/keys"
NODE_HOSTNAME="$(hostname)"

read -r -p "Enter the email to use for the GitHub SSH key: " EMAIL

mkdir -p "${HOME}/.ssh"
chmod 700 "${HOME}/.ssh"

if [[ ! -f "${HOME}/.ssh/id_ed25519" ]]; then
  echo "Generating default Ed25519 SSH key at ${HOME}/.ssh/id_ed25519 ..."
  ssh-keygen -q -t ed25519 -N "" -C "$EMAIL" -f "${HOME}/.ssh/id_ed25519"
else
  echo "SSH key already exists at ${HOME}/.ssh/id_ed25519"
fi

echo ""
echo "Paste this public key into: ${GITHUB_SSH_URL}"
echo "Suggested GitHub title: ${NODE_HOSTNAME}"
echo ""
echo "---------------- PUBLIC KEY START ----------------"
cat "${HOME}/.ssh/id_ed25519.pub"
echo "----------------- PUBLIC KEY END -----------------"
echo ""

read -r -p "Press ENTER after you have saved the key in GitHub... "

echo "Updating apt package index..."
sudo apt update

echo "Installing git and curl..."
sudo apt install -y git curl

echo "Installing uv from Astral's official installer..."
curl -LsSf https://astral.sh/uv/install.sh | sh

if ! grep -q 'HOME/.local/bin' "${HOME}/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "${HOME}/.bashrc"
fi

export PATH="${HOME}/.local/bin:${PATH}"

echo ""
echo "Installed versions:"
git --version
uv --version