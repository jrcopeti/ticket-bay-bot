#!/usr/bin/env bash
# Host only, runs before each bug-loop agent run (its stdout goes into the prompt).
# Checks the inbox (read-only), mints a write token, then claims the oldest open bug email, writes it to
# a file the sandbox mounts read-only at /opt/mail and posts the picked-up ping. A failed mint leaves
# the email unclaimed and unannounced. An empty inbox skips the agent (no model call, no mint).
# At most BUG_LOOP_MAX_WAKES (default 10) agent wakes a day, counted in a host-only file: a run past
# the cap skips like an empty inbox (no mint, no claim), and the email waits for tomorrow.
# Takes the shared gh-login lock first; a held lock skips quietly. The lock is released on any exit
# before the agent wakes; a woken run keeps it until the session-end hook releases it.
set -euo pipefail
inbox=~/host-tools/support-inbox
lock=~/.hermes/scripts/job-lock.sh
"$lock" take bug-loop || { echo '{"wakeAgent": false}'; exit 0; }
trap '"$lock" release' EXIT
cap=${BUG_LOOP_MAX_WAKES:-10}
wakes=~/.config/github-app/bug-loop-wakes
today=$(date +%F)
count=$(awk -v d="$today" '$1 == d {print $2}' "$wakes" 2>/dev/null || true)
count=${count:-0}
work=$(python3 "$inbox" list)
[ -n "$work" ] || { echo '{"wakeAgent": false}'; exit 0; }

[ "$count" -lt "$cap" ] || { echo '{"wakeAgent": false}'; exit 0; }

# Revoke on any exit before the agent wakes: a run that never starts ends no session for the hook.
trap '~/.hermes/agent-hooks/revoke-gh-token.sh --now || true; "$lock" release' EXIT
~/.hermes/scripts/mint-gh-token.sh write

out=$(python3 "$inbox" claim-next)
[ -n "$out" ] || { echo '{"wakeAgent": false}'; exit 0; }
id=$(sed -n 's/^claimed //p' <<<"$out")
subject=$(sed -n 's/^subject\t//p' <<<"$out")

printf '%s %s\n' "$today" $((count + 1)) > "$wakes"
find ~/mail -name '*.txt' -mtime +7 -delete
(umask 027; python3 "$inbox" read "$id" > ~/mail/"$id".txt)

# Subject only, cut to 100 characters; the webhook stays outside the sandbox.
if [ -s ~/.config/agent-notify/webhook ]; then
  jq -n --arg s "${subject:0:100}" '{content: ("🎫 Picked up a bug report: " + $s + ". Working on it.")}' |
    curl -fsS -m 10 -H 'Content-Type: application/json' -d @- "$(cat ~/.config/agent-notify/webhook)" >/dev/null ||
    echo "(picked-up ping failed)" >&2
fi

trap - EXIT
echo "EMAIL FILE: /opt/mail/$id.txt"
