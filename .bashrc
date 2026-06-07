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
    # DISABLED 2026-05-28: was sourcing on every shell start; ask/ask-local/ask-bedrock
    # functions removed. Re-enable by uncommenting if you want the LLM CLI back.
    # [[ -f ~/.llm-fallback.sh ]] && source ~/.llm-fallback.sh

elif [[ "$OS_TYPE" == "Linux" ]]; then
    # Ubuntu specific
    alias open='xdg-open'
    alias aider='aider --model ollama/qwen3-coder:30b'

    # Source LLM fallback if exists
    # DISABLED 2026-05-28 (Linux branch — kept disabled to match Windows for consistency)
    # [[ -f ~/.llm-fallback.sh ]] && source ~/.llm-fallback.sh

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
    # DISABLED 2026-05-28 (Mac branch — kept disabled to match Windows for consistency)
    # [[ -f ~/.llm-fallback.sh ]] && source ~/.llm-fallback.sh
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
# CLAUDE CODE INTEGRATIONS
# ============================================
# Wrap `claude` so `claude agents` also opens the local subagent web
# dashboard (~/.claude/dashboard/web.py). All other subcommands pass
# through unchanged via `command claude "$@"`.
claude() {
    # Defensive wrapper. Uses bash's POSIX inline-prefix syntax
    # `VAR1=val1 VAR2=val2 cmd` which sets the vars only for the child
    # process — no `env` utility, no subshell, no PTY issues on Cygwin/Git
    # Bash. The calling shell's env is unchanged.
    #
    # CLAUDE_CODE_DISABLE_AGENT_VIEW=1        -> fix for the "claude agents"
    #   tab title. Disables Claude Code's agent-view subsystem (built-in
    #   `claude agents` subcommand, --bg flag, /background slash command,
    #   on-demand daemon). Hook-based Subagent Dashboard is unaffected.
    # CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1    -> belt-and-suspenders for
    #   any other title-setting paths.
    #
    # To get agent-view features back for one run, bypass this wrapper: command claude
    #
    # Dashboard auto-launch disabled (2026-05-24). To re-enable, uncomment:
    # if [[ "$1" == "agents" ]]; then _claude_dashboard_ensure; fi
    CLAUDE_CODE_DISABLE_AGENT_VIEW=1 CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1 command claude "$@"
}

# Idempotently ensure the dashboard is up; open a browser tab pointing at it.
# Uses a python socket probe (no netstat parsing) so it works the same on
# Windows/Git Bash, Linux, and macOS.
_claude_dashboard_ensure() {
    local web_py="$HOME/.claude/dashboard/web.py"
    [[ -f "$web_py" ]] || {
        echo "[claude wrapper] dashboard not installed at $web_py" >&2
        return 0
    }

    # Returns the first listening port in 3050..3059, or empty.
    local port
    port=$(python -c '
import socket, sys
for p in range(3050, 3060):
    s = socket.socket(); s.settimeout(0.05)
    try:
        s.connect(("127.0.0.1", p)); print(p); sys.exit(0)
    except OSError: pass
    finally: s.close()
sys.exit(1)
' 2>/dev/null)

    if [[ -n "$port" ]]; then
        # Already running — just pop a fresh browser tab.
        _claude_open_url "http://localhost:$port"
        return 0
    fi

    # Launch detached so the dashboard outlives this terminal. The dashboard
    # itself runs webbrowser.open() on startup, so the tab opens on its own.
    # IDLE_SHUTDOWN_SEC=0 disables the watchdog (auto-launched ⇒ keep alive).
    (IDLE_SHUTDOWN_SEC=0 nohup python "$web_py" \
        > "$HOME/.claude/dashboard/web.log" 2>&1 &)
}

# Cross-platform "open URL in default browser".
_claude_open_url() {
    local url="$1"
    case "$OS_TYPE" in
        Windows) cmd //c start "" "$url" >/dev/null 2>&1 ;;
        Mac)     open "$url" >/dev/null 2>&1 ;;
        Linux)   xdg-open "$url" >/dev/null 2>&1 ;;
    esac
}

# ============================================
# LOCAL OVERRIDES (machine-specific, not synced)
# ============================================
# Create ~/.bashrc.local for machine-specific settings
[[ -f ~/.bashrc.local ]] && source ~/.bashrc.local
export PATH="$LOCALAPPDATA/Zellij:$PATH"
