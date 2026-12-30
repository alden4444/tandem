#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$HOME/.gemini/skills/claude"
GEMINI_MD="$HOME/.gemini/GEMINI.md"

chmod +x "$REPO_DIR/scripts/claude-ask"
mkdir -p "$(dirname "$SKILL_DIR")"

if [[ -L "$SKILL_DIR" ]]; then
    ln -sfn "$REPO_DIR" "$SKILL_DIR"
elif [[ -e "$SKILL_DIR" ]]; then
    backup_dir="$HOME/.cache/agy-claude/backups"
    mkdir -p "$backup_dir"
    backup="$backup_dir/claude.bak.$(date +%Y%m%d%H%M%S)"
    mv "$SKILL_DIR" "$backup"
    ln -s "$REPO_DIR" "$SKILL_DIR"
    echo "Backed up existing skill to $backup"
else
    ln -s "$REPO_DIR" "$SKILL_DIR"
fi

echo "Linked $SKILL_DIR -> $REPO_DIR"

if [[ -f "$GEMINI_MD" ]]; then
    if ! grep -q "## Model Routing" "$GEMINI_MD"; then
        printf '\n' >> "$GEMINI_MD"
        cat "$REPO_DIR/snippets/gemini-routing.md" >> "$GEMINI_MD"
        echo "Appended routing rules to $GEMINI_MD"
    else
        echo "Routing rules already present in $GEMINI_MD (left untouched)"
    fi
else
    cp "$REPO_DIR/snippets/gemini-routing.md" "$GEMINI_MD"
    echo "Created $GEMINI_MD with routing rules"
fi

echo "Optional: source or copy snippets/statusline-claude.sh into ~/.gemini/antigravity-cli/statusline.sh"
