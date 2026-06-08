#!/bin/bash
set -e

# claude-code is installed at image-build time by the local devcontainer
# feature at .devcontainer/features/claude-code/. Do not reinstall here.

# Setup simplified bash prompt
echo "Setting up bash prompt..."
cat >> ~/.bashrc << 'PROMPT_EOF'

# Simplified bash prompt (last 2 path levels + git branch)
__simple_prompt() {
    local git_user=$(git config user.name 2>/dev/null || echo "$USER")
    local git_branch=$(git branch --show-current 2>/dev/null)
    local rel_path=$(echo "$PWD" | awk -F'/' '{print $(NF-1)"/"$NF}')

    local cyan='\[\033[0;36m\]'
    local blue='\[\033[1;34m\]'
    local green='\[\033[0;32m\]'
    local reset='\[\033[0m\]'

    if [ -n "$git_branch" ]; then
        PS1="${green}@${git_user}${reset} ${blue}${rel_path}${reset} ${cyan}(${git_branch})${reset} \$ "
    else
        PS1="${green}@${git_user}${reset} ${blue}${rel_path}${reset} \$ "
    fi
}
PROMPT_COMMAND="__simple_prompt"
PROMPT_EOF
echo "✓ bash prompt configured"

if [ -z "${AWS_BEARER_TOKEN_BEDROCK:-}" ]; then
    echo "⚠️  AWS_BEARER_TOKEN_BEDROCK is empty — claude will fail to call Bedrock."
    echo "   See .devcontainer/README.md for how to populate .devcontainer/.env."
fi

echo "----- Runtime parity check -----"
echo "node:        $(node --version)"
echo "npm:         $(npm --version)"
echo "claude:      $(claude --version 2>/dev/null || echo 'NOT FOUND')"
echo "aws cli:     $(aws --version 2>&1 | head -1)"
echo "--------------------------------"