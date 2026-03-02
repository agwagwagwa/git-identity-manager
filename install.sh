#!/usr/bin/env bash
# Git Identity Manager - Install Script
# Sets up multi-identity git configuration with GPG signing and SSH per-account.
#
# Usage: ./install.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.config/git"
HOOKS_DIR="${CONFIG_DIR}/hooks"
IDENTITIES_FILE="${CONFIG_DIR}/identities.conf"

echo ""
echo "=== Git Identity Manager - Install ==="
echo ""

# Create directories
mkdir -p "$HOOKS_DIR"
mkdir -p "${HOME}/.ssh"
chmod 700 "${HOME}/.ssh"

# Copy hooks
cp "${SCRIPT_DIR}/pre-commit" "${HOOKS_DIR}/pre-commit"
cp "${SCRIPT_DIR}/prepare-commit-msg" "${HOOKS_DIR}/prepare-commit-msg"
chmod +x "${HOOKS_DIR}/pre-commit" "${HOOKS_DIR}/prepare-commit-msg"
echo "Installed hooks to ${HOOKS_DIR}/"

# Copy add-identity script
cp "${SCRIPT_DIR}/add-identity.sh" "${CONFIG_DIR}/add-identity.sh"
chmod +x "${CONFIG_DIR}/add-identity.sh"
echo "Installed add-identity.sh to ${CONFIG_DIR}/"

# Create identities.conf if it doesn't exist
if [ ! -f "$IDENTITIES_FILE" ]; then
    cat > "$IDENTITIES_FILE" << 'HEADER'
# Git Identities Configuration
# Format: label:username:email:gpg_key_id:ssh_host
# GPG key IDs are populated automatically by add-identity.sh
# ssh_host is the SSH config Host alias (e.g., github.com-personal)
# Lines starting with # are ignored

HEADER
    echo "Created empty ${IDENTITIES_FILE}"
else
    echo "Identities file already exists: ${IDENTITIES_FILE}"
fi

# Set global git config
git config --global core.hooksPath "$HOOKS_DIR"
git config --global init.defaultBranch main
git config --global gpg.program gpg

# Set sentinel identity (so git doesn't reject commits before hooks run)
git config --global user.name "UNCONFIGURED"
git config --global user.email "unconfigured@invalid"

echo "Configured global git settings"
echo ""
echo "=== Installation complete ==="
echo ""
echo "Next steps:"
echo "  1. Run '${CONFIG_DIR}/add-identity.sh' to add each GitHub identity"
echo "  2. Add the generated SSH and GPG public keys to each GitHub account"
echo "  3. When you commit in a new repo, you'll be prompted to select an identity"
echo ""
