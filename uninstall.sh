#!/usr/bin/env bash
# Git Identity Manager - Uninstall Script
# Removes the global hooks and resets git config.
# Does NOT delete identities.conf, GPG keys, or SSH keys.
#
# Usage: ./uninstall.sh

set -euo pipefail

CONFIG_DIR="${HOME}/.config/git"
HOOKS_DIR="${CONFIG_DIR}/hooks"

echo ""
echo "=== Git Identity Manager - Uninstall ==="
echo ""

# Remove hooks
if [ -d "$HOOKS_DIR" ]; then
    rm -f "${HOOKS_DIR}/pre-commit"
    rm -f "${HOOKS_DIR}/prepare-commit-msg"
    rmdir "$HOOKS_DIR" 2>/dev/null || true
    echo "Removed hooks from ${HOOKS_DIR}/"
fi

# Remove add-identity script
if [ -f "${CONFIG_DIR}/add-identity.sh" ]; then
    rm -f "${CONFIG_DIR}/add-identity.sh"
    echo "Removed add-identity.sh"
fi

# Unset global git config
git config --global --unset core.hooksPath 2>/dev/null || true
git config --global --unset user.name 2>/dev/null || true
git config --global --unset user.email 2>/dev/null || true
echo "Cleared global git config (core.hooksPath, user.name, user.email)"

echo ""
echo "=== Uninstall complete ==="
echo ""
echo "Note: The following were NOT removed (manual cleanup if needed):"
echo "  - ${CONFIG_DIR}/identities.conf"
echo "  - SSH keys (~/.ssh/id_github_*)"
echo "  - GPG keys (use 'gpg --list-keys' and 'gpg --delete-key <ID>')"
echo "  - SSH config entries (~/.ssh/config)"
echo ""
