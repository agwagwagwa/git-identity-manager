# Git Identity Manager

Multi-account git identity management with GPG signing and SSH host aliases.

## Features

- **No global identity** — forces you to set an identity per-repository
- **Interactive selection** — prompts with a menu when committing in a new repo
- **GPG commit signing** — automatic signing with the correct key per identity
- **SSH host aliases** — auto-rewrites remotes to use the correct SSH key
- **Agent support** — blocks commits with helpful errors when `$AGENT` is set (for AI coding assistants)
- **Co-authored-by management** — strips existing trailers, adds agent attribution when `$AGENT` is set

## Install

```bash
git clone <this-repo>
cd git-identity-manager
./install.sh
```

## Add an identity

```bash
~/.config/git/add-identity.sh
```

This will prompt for:
- **Label** — short name like `personal`, `work`, `oss`
- **Username** — your GitHub username
- **Email** — your GitHub noreply email (e.g., `123456+user@users.noreply.github.com`)

It then generates:
- SSH key at `~/.ssh/id_github_<label>`
- GPG key (RSA 4096, no password)
- SSH config entry for `github.com-<label>`
- Entry in `~/.config/git/identities.conf`

**After adding an identity**, add the keys to GitHub:
1. SSH key: `cat ~/.ssh/id_github_<label>.pub` → GitHub → Settings → SSH keys
2. GPG key: `gpg --armor --export <key-id>` → GitHub → Settings → GPG keys

## Usage

Just commit as normal. If no identity is set for the repo:

- **Interactive terminal**: shows a numbered menu to pick an identity
- **Non-interactive + `$AGENT` set**: errors with instructions for the user
- **Non-interactive**: errors with generic message

Once you select an identity, it's saved to the repo's local config and remotes are rewritten to use the correct SSH alias.

## Agent support

When `$AGENT` is set:
- All `Co-authored-by` trailers are stripped from commit messages
- A new `Co-authored-by: <agent-name> <agent@placeholder>` is added
- If `$AGENT=1`, the name defaults to "OpenCode (Unknown Agent)"

Example:
```bash
AGENT="Claude Code" git commit -m "fix bug"
# Commit message will have: Co-authored-by: Claude Code <agent@placeholder>
```

## Uninstall

```bash
./uninstall.sh
```

This removes hooks and global config but preserves identities, SSH keys, and GPG keys.

## Files

| File | Purpose |
|------|---------|
| `~/.config/git/hooks/pre-commit` | Identity gate and remote rewriting |
| `~/.config/git/hooks/prepare-commit-msg` | Co-authored-by management |
| `~/.config/git/identities.conf` | Identity registry |
| `~/.config/git/add-identity.sh` | Interactive identity creation |
| `~/.ssh/id_github_<label>` | SSH keys per identity |
| `~/.ssh/config` | SSH host aliases |
