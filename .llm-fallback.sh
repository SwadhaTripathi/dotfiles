#!/bin/bash
# LLM CLI with AWS Bedrock + Ollama fallback
# Usage: source ~/.llm-fallback.sh
#        ask "your question here"

# Use the Python script for queries
ASK_SCRIPT="$HOME/bin/ask"

# Wrapper functions
ask() {
    python "$ASK_SCRIPT" "$@"
}

ask-local() {
    python "$ASK_SCRIPT" --local "$@"
}

ask-bedrock() {
    python "$ASK_SCRIPT" --bedrock "$@"
}

# Also keep llm CLI working for Ollama
alias llm-local="llm -m qwen3-coder:30b"

# Only show message once per day in interactive shells
if [[ $- == *i* ]] && [[ -t 1 ]]; then
    _llm_marker="$HOME/.llm-fallback-shown-$(date +%Y%m%d)"
    if [ ! -f "$_llm_marker" ]; then
        touch "$_llm_marker"
        # Clean up old marker files
        find "$HOME" -maxdepth 1 -name ".llm-fallback-shown-*" -mtime +1 -delete 2>/dev/null
        echo "LLM fallback loaded. Commands:"
        echo "  ask 'question'         - Try Bedrock, fallback to Ollama"
        echo "  ask-local 'question'   - Use Ollama directly (offline)"
        echo "  ask-bedrock 'question' - Use Bedrock directly"
        echo "  llm-local 'question'   - Use llm CLI with Ollama"
    fi
    unset _llm_marker
fi
