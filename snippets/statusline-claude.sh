#!/usr/bin/env bash
# Optional snippet for ~/.gemini/antigravity-cli/statusline.sh
# Only while actively waiting for Claude, sets:
#   seg_claude      Anthropic-orange (#D77757) "✳ Waiting for Claude to <task>…"
#   seg_claude_ctx  Claude's context-window bar, e.g. "✳ ━───────── 8%"
# Append both to your segments, ideally with seg_claude_ctx right after your own context bar.

C_CLAUDE=$'\033[38;2;215;119;87m'
C_VALUE=$'\033[38;5;255m'
C_MUTED=$'\033[38;5;245m'
C_DIM=$'\033[38;5;242m'
C_RESET=$'\033[0m'

seg_claude=""
seg_claude_ctx=""
claude_state="$HOME/.cache/agy-claude/state.json"
if [[ -f "$claude_state" ]]; then
    if c_parsed=$(jq -r '[(.status // ""), (.model // ""), (.pid // 0 | tostring), (.ctx_pct // "" | tostring), (.task // "")] | .[]' "$claude_state" 2>/dev/null); then
        mapfile -t c_fields <<< "$c_parsed"
        c_status="${c_fields[0]:-}"
        c_model="${c_fields[1]:-}"
        c_pid="${c_fields[2]:-0}"
        c_pct="${c_fields[3]:-}"
        c_task="${c_fields[4]:-}"
        if [[ "$c_status" == "running" && "$c_pid" =~ ^[0-9]+$ && "$c_pid" -gt 0 ]] && kill -0 "$c_pid" 2>/dev/null; then
            now_ts=$(date +%s)
            c_frames=(· ✢ ✳ ✶ ✻ ✽ ✻ ✶ ✳ ✢)
            c_glyph="${c_frames[$(( now_ts % ${#c_frames[@]} ))]}"
            if [[ -n "$c_task" ]]; then
                seg_claude="${C_CLAUDE}${c_glyph} Waiting for Claude to ${c_task}…${C_RESET}"
            else
                seg_claude="${C_CLAUDE}${c_glyph} Waiting for Claude (${c_model})…${C_RESET}"
            fi
            if [[ "$c_pct" =~ ^[0-9]+$ ]]; then
                (( c_pct > 100 )) && c_pct=100
                c_filled=$(( (c_pct + 5) / 10 ))
                c_bar_filled=""
                c_bar_empty=""
                for ((i = 0; i < 10; i++)); do
                    if (( i < c_filled )); then c_bar_filled+="━"; else c_bar_empty+="─"; fi
                done
                seg_claude_ctx="${C_CLAUDE}✳ ${c_bar_filled}${C_DIM}${c_bar_empty} ${C_VALUE}${c_pct}%${C_RESET}"
            fi
        fi
    fi
fi
