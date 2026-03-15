# Dotfiles

Cross-platform bash configuration for Windows (Git Bash), Ubuntu, and macOS.

## Quick Install

```bash
git clone https://github.com/YOUR_USERNAME/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

## What's Included

| File | Purpose |
|------|---------|
| `.bashrc` | Main shell config with OS detection |
| `.bash_profile` | Sources .bashrc (for macOS login shells) |
| `.dircolors` | Custom LS colors (green dirs, orange dotfiles) |
| `.llm-fallback.sh` | LLM CLI with Bedrock + Ollama fallback |
| `install.sh` | Symlink installer with backup |

## Machine-Specific Settings

Create `~/.bashrc.local` for settings that shouldn't sync:

```bash
# Example ~/.bashrc.local
export MY_LOCAL_VAR="value"
alias myalias='something'
```

## macOS Setup

After install, set bash as default and install GNU coreutils:

```bash
chsh -s /bin/bash
brew install coreutils
```

## Syncing Changes

**After editing on any machine:**
```bash
cd ~/dotfiles && git add -A && git commit -m "Update config" && git push
```

**On other machines:**
```bash
cd ~/dotfiles && git pull && source ~/.bashrc
```
