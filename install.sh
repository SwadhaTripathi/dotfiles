#!/bin/bash
# Dotfiles installer - works on Windows (Git Bash), Linux, and macOS
# Usage: cd ~/dotfiles && chmod +x install.sh && ./install.sh

set -e

DOTFILES_DIR="$HOME/dotfiles"
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

# Files to symlink
FILES=(".bashrc" ".bash_profile" ".dircolors" ".llm-fallback.sh")

echo "==================================="
echo "Dotfiles Installer"
echo "==================================="
echo "Source: $DOTFILES_DIR"
echo "Backup: $BACKUP_DIR"
echo ""

# Detect OS
case "$(uname -s)" in
    Linux*)                   OS_TYPE="Linux" ;;
    Darwin*)                  OS_TYPE="Mac" ;;
    MINGW*|MSYS*|CYGWIN*)     OS_TYPE="Windows" ;;
    *)                        OS_TYPE="Unknown" ;;
esac
echo "Detected OS: $OS_TYPE"
echo ""

# Create backup directory
mkdir -p "$BACKUP_DIR"

for file in "${FILES[@]}"; do
    target="$HOME/$file"
    source="$DOTFILES_DIR/$file"

    # Skip if source doesn't exist
    if [[ ! -f "$source" ]]; then
        echo "SKIP: $file (not in dotfiles)"
        continue
    fi

    # Backup existing file (only if it's a real file, not a symlink)
    if [[ -f "$target" ]] && [[ ! -L "$target" ]]; then
        echo "BACKUP: $target -> $BACKUP_DIR/"
        mv "$target" "$BACKUP_DIR/"
    fi

    # Remove existing symlink
    if [[ -L "$target" ]]; then
        rm "$target"
    fi

    # Create symlink
    echo "LINK: $source -> $target"
    ln -s "$source" "$target"
done

echo ""

# macOS: Suggest setting bash as default shell
if [[ "$OS_TYPE" == "Mac" ]]; then
    if [[ "$SHELL" != *"bash"* ]]; then
        echo "==================================="
        echo "macOS: Your default shell is not bash."
        echo "To set bash as default, run:"
        echo "  chsh -s /bin/bash"
        echo ""
        echo "For better ls colors, install GNU coreutils:"
        echo "  brew install coreutils"
        echo "==================================="
    fi
fi

# Check if backup is empty and remove it
if [[ -z "$(ls -A "$BACKUP_DIR" 2>/dev/null)" ]]; then
    rmdir "$BACKUP_DIR"
    echo "No files needed backup."
else
    echo "Backups saved to: $BACKUP_DIR"
fi

echo ""
echo "Done! Restart your terminal or run:"
echo "  source ~/.bashrc"
