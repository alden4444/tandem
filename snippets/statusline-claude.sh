#!/usr/bin/env bash
# Optional snippet for ~/.gemini/antigravity-cli/statusline.sh
#
# Requires (set by your statusline before sourcing):
#   session_id  agy's .session_id from stdin JSON (== ANTIGRAVITY_CONVERSATION_ID)
#   width       terminal width (used to truncate the top line)
#   seg_model   your normal model segment (overridden while Claude runs)
#
# Reads ONLY ~/.cache/agy-claude/state-${session_id}.json, so other chats never bleed in.
# Sets:
#   claude_line     left-aligned line to print ABOVE the main bar (empty when idle):
#                     running -> orange "✳ Waiting for Claude[ to <task>]…"
#                     error   -> coral  "✕ Claude failed: <error>" (for 60s)
#   seg_model       replaced with orange "claude <model>" while running
#   seg_claude_ctx  Claude context bar while running, e.g. "✳ ━───────── 8%"
#
# Output pattern (right-align computed on the main bar only):
#   [[ -n "$claude_line" ]] && printf '%s\n' "$claude_line"
#   printf '%s%s\n' "$padding" "$output"

C_CLAUDE=$'\033[38;2;215;119;87m'
C_ERROR=$'\033[38;2;242;121;143m'
C_VALUE=$'\033[38;5;255m'
C_MUTED=$'\033[38;5;245m'
C_DIM=$'\033[38;5;242m'
C_RESET=$'\033[0m'

claude_line=""
seg_claude_ctx=""
if [[ -n "${session_id:-}" ]]; then
    claude_state="$HOME/.cache/agy-claude/state-${session_id//[^A-Za-z0-9._-]/_}.json"
    if [[ -f "$claude_state" ]] && c_parsed=$(jq -r '
            def s: tostring | gsub("[\r\n\t]"; " ");
            [(.status // "" | s), (.model // "" | s), (.pid // 0 | s), (.ctx_pct // "" | s),
             (.task // "" | s), (.error // "" | s), (.ts // 0 | s)] | .[]
        ' "$claude_state" 2>/dev/null); then
        mapfile -t c_fields <<< "$c_parsed"
        c_status="${c_fields[0]:-}"
        c_model="${c_fields[1]:-}"
        c_pid="${c_fields[2]:-0}"
        c_pct="${c_fields[3]:-}"
        c_task="${c_fields[4]:-}"
        c_err="${c_fields[5]:-}"
        c_ts="${c_fields[6]:-0}"
        printf -v now_ts '%(%s)T' -1

        claude_text=""
        claude_color=""
        if [[ "$c_status" == "running" && "$c_pid" =~ ^[1-9][0-9]*$ ]] && kill -0 "$c_pid" 2>/dev/null; then
            seg_model="${C_CLAUDE}claude ${C_MUTED}${c_model}${C_RESET}"
            claude_text="✳ Waiting for Claude${c_task:+ to ${c_task}}…"
            claude_color="$C_CLAUDE"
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
        elif [[ "$c_status" == "error" && "$c_ts" =~ ^[0-9]+$ ]] && (( now_ts - c_ts <= 60 )); then
            claude_text="✕ Claude failed${c_err:+: ${c_err}}"
            claude_color="$C_ERROR"
        fi

        if [[ -n "$claude_text" ]]; then
            max=$(( ${width:-80} - 1 ))
            (( max > 1 && ${#claude_text} > max )) && claude_text="${claude_text:0:max-1}…"
            claude_line="${claude_color}${claude_text}${C_RESET}"
        fi
    fi
fi
