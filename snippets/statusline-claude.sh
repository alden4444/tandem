#!/usr/bin/env bash
# Optional snippet for ~/.gemini/antigravity-cli/statusline.sh
# Shows an Anthropic-orange (#D77757) glyph + model while Claude runs and for 120s after.

C_CLAUDE=$'\033[38;2;215;119;87m'
C_MUTED=$'\033[38;5;245m'
C_RESET=$'\033[0m'

seg_claude=""
claude_state="$HOME/.cache/agy-claude/state.json"
if [[ -f "$claude_state" ]]; then
    if c_parsed=$(jq -r '[(.status // ""), (.model // ""), (.pid // 0 | tostring), (.ts // 0 | tostring)] | .[]' "$claude_state" 2>/dev/null); then
        mapfile -t c_fields <<< "$c_parsed"
        c_status="${c_fields[0]:-}"
        c_model="${c_fields[1]:-}"
        c_pid="${c_fields[2]:-0}"
        c_ts="${c_fields[3]:-0}"
        now_ts=$(date +%s)
        if [[ "$c_status" == "running" && "$c_pid" =~ ^[0-9]+$ && "$c_pid" -gt 0 ]] && kill -0 "$c_pid" 2>/dev/null; then
            c_frames=(· ✢ ✳ ✶ ✻ ✽ ✻ ✶ ✳ ✢)
            c_glyph="${c_frames[$(( now_ts % ${#c_frames[@]} ))]}"
            seg_claude="${C_CLAUDE}${c_glyph} claude${C_MUTED} ${c_model}${C_RESET}"
        elif [[ "$c_status" == "done" && "$c_ts" =~ ^[0-9]+$ && $(( now_ts - c_ts )) -le 120 ]]; then
            seg_claude="${C_CLAUDE}✳ claude${C_MUTED} ${c_model}${C_RESET}"
        fi
    fi
fi
