#!/usr/bin/env bash
# Optional snippet for ~/.gemini/antigravity-cli/statusline.sh
# While Claude runs (and for 120s after), sets:
#   seg_claude      Anthropic-orange (#D77757) glyph + model, e.g. "✳ claude opus"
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
    if c_parsed=$(jq -r '[(.status // ""), (.model // ""), (.pid // 0 | tostring), (.ts // 0 | tostring), (.ctx_pct // "" | tostring)] | .[]' "$claude_state" 2>/dev/null); then
        mapfile -t c_fields <<< "$c_parsed"
        c_status="${c_fields[0]:-}"
        c_model="${c_fields[1]:-}"
        c_pid="${c_fields[2]:-0}"
        c_ts="${c_fields[3]:-0}"
        c_pct="${c_fields[4]:-}"
        now_ts=$(date +%s)
        if [[ "$c_status" == "running" && "$c_pid" =~ ^[0-9]+$ && "$c_pid" -gt 0 ]] && kill -0 "$c_pid" 2>/dev/null; then
            c_frames=(· ✢ ✳ ✶ ✻ ✽ ✻ ✶ ✳ ✢)
            c_glyph="${c_frames[$(( now_ts % ${#c_frames[@]} ))]}"
            seg_claude="${C_CLAUDE}${c_glyph} claude${C_MUTED} ${c_model}${C_RESET}"
        elif [[ "$c_status" == "done" && "$c_ts" =~ ^[0-9]+$ && $(( now_ts - c_ts )) -le 120 ]]; then
            seg_claude="${C_CLAUDE}✳ claude${C_MUTED} ${c_model}${C_RESET}"
        fi
        if [[ -n "$seg_claude" && "$c_pct" =~ ^[0-9]+$ ]]; then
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
