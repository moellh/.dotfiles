#!/bin/bash
#
# Ask the Hermes agent on the 'hermes' host a one-shot question and show its
# reply as a notification, truncated to at most 20 words.
#
# Each call starts a fresh session on the remote agent, which may use tools
# before answering. Usage:
#
#   ask-hermes.sh            # prompt via rofi
#   ask-hermes.sh "prompt"   # prompt from arguments (useful for testing)

set -u

SSH_HOST="hermes"
MAX_WORDS=20
SSH_TIMEOUT=300
NOTIFY_ID=91337
LOG_FILE="/tmp/ask-hermes.log"

if [ "$#" -gt 0 ]; then
    prompt="$*"
else
    prompt=$(rofi -dmenu -i -no-show-icons -p "Ask Hermes:" -window-title "Hermes" </dev/null) || exit 0
fi

# Trim surrounding whitespace.
prompt=$(printf '%s' "$prompt" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
[ -n "$prompt" ] || exit 0

notify() {
    dunstify -a "Hermes" -r "$NOTIFY_ID" -u "$1" -t "$3" "Hermes" "$2"
}

notify low "Thinking…" 0

# Base64 keeps the prompt intact through ssh's remote-shell re-parsing.
encoded=$(printf '%s' "$prompt" | base64 -w0)
remote_cmd="export PATH=\"\$HOME/.local/bin:\$PATH\"; hermes --oneshot=\"\$(printf '%s' '$encoded' | base64 -d)\""

err_file=$(mktemp)
reply=$(timeout "$SSH_TIMEOUT" ssh -o BatchMode=yes -o ConnectTimeout=10 "$SSH_HOST" "$remote_cmd" 2>"$err_file")
status=$?

if [ "$status" -ne 0 ]; then
    if [ "$status" -eq 124 ]; then
        notify critical "Timed out after ${SSH_TIMEOUT}s." 20000
    else
        notify critical "Request failed (ssh/hermes exited $status)." 20000
    fi
    { printf '[%s] status=%s prompt=%s\n' "$(date -Is)" "$status" "$prompt"; cat "$err_file"; } >>"$LOG_FILE" 2>/dev/null
    rm -f "$err_file"
    exit 1
fi
rm -f "$err_file"

# Strip ANSI escapes, flatten to one line, drop simple Markdown decoration.
clean=$(printf '%s' "$reply" \
    | sed -e 's/\x1b\[[0-9;?]*[ -\/]*[@-~]//g' \
    | tr '\r\n\t' '   ' \
    | sed -e 's/`\{1,3\}//g' -e 's/\*\*//g' \
    | sed -e 's/[[:space:]]\+/ /g' -e 's/^ //' -e 's/ $//')

if [ -z "$clean" ]; then
    notify critical "The agent returned no response." 20000
    exit 1
fi

# Keep only the first MAX_WORDS words, marking omitted text with an ellipsis.
clean=$(printf '%s' "$clean" | awk -v n="$MAX_WORDS" '{
    for (i = 1; i <= n && i <= NF; i++) printf "%s%s", (i > 1 ? " " : ""), $i
    if (NF > n) printf "…"
}')

# Dunst parses a small subset of HTML; escape characters that would break it.
body=$(printf '%s' "$clean" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g')

notify normal "$body" 15000
