#!/usr/bin/env bash
# Add a new git identity with GPG key generation
# Usage: ~/.config/git/add-identity.sh
#
# Prompts for: label, username, email
# Generates: GPG key (RSA 4096, no password, sign-only, no expiry)
# Appends: entry to ~/.config/git/identities.conf

set -euo pipefail

IDENTITIES_FILE="${HOME}/.config/git/identities.conf"

if ! [ -t 0 ] || ! [ -t 1 ]; then
    echo "error: This script must be run in an interactive terminal." >&2
    exit 1
fi

echo ""
echo "=== Add Git Identity ==="
echo ""

read -rp "Label (short name, e.g. 'work', 'personal'): " LABEL
if [ -z "$LABEL" ]; then
    echo "error: Label cannot be empty." >&2
    exit 1
fi

# Check for duplicate label
if [ -f "$IDENTITIES_FILE" ] && grep -q "^${LABEL}:" "$IDENTITIES_FILE"; then
    echo "error: An identity with label '$LABEL' already exists." >&2
    exit 1
fi

read -rp "GitHub username: " USERNAME
if [ -z "$USERNAME" ]; then
    echo "error: Username cannot be empty." >&2
    exit 1
fi

read -rp "Email (e.g. 123456+user@users.noreply.github.com): " EMAIL
if [ -z "$EMAIL" ]; then
    echo "error: Email cannot be empty." >&2
    exit 1
fi

# SSH host alias for this identity
SSH_HOST="github.com-${LABEL}"
SSH_KEY_FILE="${HOME}/.ssh/id_github_${LABEL}"

echo ""
echo "Generating SSH key: $SSH_KEY_FILE"
ssh-keygen -t ed25519 -C "$EMAIL" -f "$SSH_KEY_FILE" -N "" 2>&1

# Add SSH config entry
SSH_CONFIG="${HOME}/.ssh/config"
if ! grep -q "^Host ${SSH_HOST}$" "$SSH_CONFIG" 2>/dev/null; then
    echo "" >> "$SSH_CONFIG"
    echo "# GitHub - ${LABEL} (${USERNAME})" >> "$SSH_CONFIG"
    echo "Host ${SSH_HOST}" >> "$SSH_CONFIG"
    echo "  HostName github.com" >> "$SSH_CONFIG"
    echo "  User git" >> "$SSH_CONFIG"
    echo "  IdentityFile ${SSH_KEY_FILE}" >> "$SSH_CONFIG"
    echo "  IdentitiesOnly yes" >> "$SSH_CONFIG"
    echo "Added SSH config for Host ${SSH_HOST}" 
fi

echo ""
echo "Generating GPG key for: $USERNAME <$EMAIL>"
echo ""

gpg --batch --passphrase '' --quick-gen-key "${USERNAME} <${EMAIL}>" rsa4096 sign 0 2>&1

# Extract the key ID
GPG_KEY="$(gpg --list-keys --keyid-format long "$EMAIL" 2>/dev/null | grep '^pub' | head -1 | sed 's|.*/\([^ ]*\) .*|\1|')"

if [ -z "$GPG_KEY" ]; then
    echo "error: Failed to extract GPG key ID." >&2
    exit 1
fi

# Ensure identities file exists with header
if [ ! -f "$IDENTITIES_FILE" ]; then
    mkdir -p "$(dirname "$IDENTITIES_FILE")"
    cat > "$IDENTITIES_FILE" << 'HEADER'
# Git Identities Configuration
# Format: label:username:email:gpg_key_id:ssh_host
# GPG key IDs are populated automatically by add-identity.sh
# ssh_host is the SSH config Host alias (e.g., github.com-personal)
# Lines starting with # are ignored

HEADER
fi

# Append the new identity
echo "${LABEL}:${USERNAME}:${EMAIL}:${GPG_KEY}:${SSH_HOST}" >> "$IDENTITIES_FILE"

echo ""
echo "=== Identity added successfully ==="
echo ""
echo "  Label:    $LABEL"
echo "  Username: $USERNAME"
echo "  Email:    $EMAIL"
echo "  GPG Key:  $GPG_KEY"
echo "  SSH Host: $SSH_HOST"
echo ""
echo "=== Next steps ==="
echo ""
echo "1. Add the SSH public key to GitHub (Settings -> SSH and GPG keys -> New SSH key):"
echo "   cat ${SSH_KEY_FILE}.pub"
echo ""
echo "2. Add the GPG public key to GitHub (Settings -> SSH and GPG keys -> New GPG key):"
echo "   gpg --armor --export $GPG_KEY"
echo ""
