## Git Identity Manager

GIM Allows you to manage multiple accounts for git-related services, assuming each service support GPG and SSH keys.

New repositories will have `user.name` and `user.email` unset, and GIM's pre-commit hook will always ask you which identity you wish to use with this repository.

## Installation

```bash
git clone https://github.com/agwagwagwa/git-identity-manager.git
cd git-identity-manager
./install.sh
```

## Add an identity

```bash
~/.config/git/add-identity.sh
```

This will ask you for a label, username, and email. GIM will generate a new SSH and GPG key for this identity for you, and configure an SSH config entry to ensure the right SSH key is used per-identity.

**After adding an identity**, add the keys to GitHub:
1. SSH key: `cat ~/.ssh/id_github_<label>.pub` → GitHub → Settings → SSH keys
2. GPG key: `gpg --armor --export <key-id>` → GitHub → Settings → GPG keys

If you think this is stupid, either go and edit `~/.config/git/identities.conf` or just dont use GIM as its designed for morons who keep using their work identity for projects with profane intentions.

## LLM's

GIM will also prevent Claude Code ~advertising~ attributing itself, allowing you to shill whatever service you want instead. By default, this will shill `OpenCode ($AGENT)` if its set correctly.

*Most* le epic agentic programming tools should set AGENT=... to set the name of the agent correctly, but some just like to set AGENT=1.



## Files

| File | Purpose |
|------|---------|
| `~/.config/git/hooks/pre-commit` | Identity gate and remote rewriting |
| `~/.config/git/hooks/prepare-commit-msg` | Co-authored-by management |
| `~/.config/git/identities.conf` | Identity registry |
| `~/.config/git/add-identity.sh` | Interactive identity creation |
| `~/.ssh/id_github_<label>` | SSH keys per identity |
| `~/.ssh/config` | SSH host aliases |
