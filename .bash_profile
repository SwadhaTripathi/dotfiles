# ~/.bash_profile - Login shell configuration
# Always source .bashrc for consistency across all shell types
#
# Why this file exists:
# - macOS Terminal opens LOGIN shells (reads .bash_profile, not .bashrc)
# - Linux terminals open NON-LOGIN shells (reads .bashrc)
# - Git Bash on Windows reads both
# This file ensures .bashrc is always loaded.

if [[ -f ~/.bashrc ]]; then
    source ~/.bashrc
fi
