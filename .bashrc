# ~/.bashrc - Cross-Platform Bash Configuration
# Synced via: https://github.com/YOUR_USERNAME/dotfiles
# Works on: Windows (Git Bash), Ubuntu, macOS

# ============================================
# OS DETECTION
# ============================================
case "$(uname -s)" in
    Linux*)                   OS_TYPE="Linux" ;;
    Darwin*)                  OS_TYPE="Mac" ;;
    MINGW*|MSYS*|CYGWIN*)     OS_TYPE="Windows" ;;
    *)                        OS_TYPE="Unknown" ;;
esac

# ============================================
# UNIVERSAL SETTINGS (all platforms)
# ============================================
export PATH="$HOME/bin:$HOME/go/bin:$PATH"
export BEDROCK_TIMEOUT=5

# Universal aliases
alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'
alias ..='cd ..'
alias ...='cd ../..'

# ============================================
# PLATFORM-SPECIFIC SETTINGS
# ============================================
if [[ "$OS_TYPE" == "Windows" ]]; then
    # Windows/Git Bash specific
    alias aider='/c/Users/e185422/aider-env/Scripts/aider.exe --model ollama/qwen3-coder:30b'
    alias aider-raw='/c/Users/e185422/aider-env/Scripts/aider.exe'
    export OLLAMA_HOST=0.0.0.0

    # Source LLM fallback if exists
    [[ -f ~/.llm-fallback.sh ]] && source ~/.llm-fallback.sh

elif [[ "$OS_TYPE" == "Linux" ]]; then
    # Ubuntu specific
    alias open='xdg-open'
    alias aider='aider --model ollama/qwen3-coder:30b'

    # Source LLM fallback if exists
    [[ -f ~/.llm-fallback.sh ]] && source ~/.llm-fallback.sh

elif [[ "$OS_TYPE" == "Mac" ]]; then
    # macOS specific
    export PATH="/opt/homebrew/bin:$PATH"
    alias aider='aider --model ollama/qwen3-coder:30b'

    # Use GNU coreutils if installed (brew install coreutils)
    if command -v gdircolors &>/dev/null; then
        alias dircolors='gdircolors'
        alias ls='gls --color=auto'
    fi

    # Source LLM fallback if exists
    [[ -f ~/.llm-fallback.sh ]] && source ~/.llm-fallback.sh
fi

# ============================================
# LS COLORS (cross-platform)
# ============================================
# Color scheme:
#   - Directories:  GREEN (bold)
#   - Dotfiles:     ORANGE (256-color: 208)
#   - Compressed:   RED (bold)
#   - No background colors (prevents illegibility)

if [[ -f ~/.dircolors ]]; then
    if command -v dircolors &>/dev/null; then
        eval "$(dircolors -b ~/.dircolors)"
    elif command -v gdircolors &>/dev/null; then
        eval "$(gdircolors -b ~/.dircolors)"
    fi
fi

# Ensure ls uses colors (platform-specific alias may override)
[[ "$OS_TYPE" != "Mac" ]] && alias ls='ls --color=auto'

# ============================================
# LOCAL OVERRIDES (machine-specific, not synced)
# ============================================
# Create ~/.bashrc.local for machine-specific settings
[[ -f ~/.bashrc.local ]] && source ~/.bashrc.local
