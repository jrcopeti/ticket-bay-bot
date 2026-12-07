#!/usr/bin/env bash
# Host only, runs before each bug-loop agent run (its stdout goes into the prompt).
# Checks the inbox (read-only), mints a write token, then claims the oldest open bug email, writes it to
# a file the sandbox mounts read-only at /opt/mail and posts the picked-up ping. A failed mint leaves
# the email unclaimed and unannounced. An empty inbox skips the agent (no model call, no mint).
# Takes the shared gh-login lock first; a held lock skips quietly. The lock is released on any exit
# before the agent wakes; a woken run keeps it until the session-end hook releases it.
# Daily wake cap: after the lock and a non-empty list, before the mint, a count at or over the cap skips
# the agent (no mint, no claim, no ping). The count is one line "<YYYY-MM-DD> <n>" (host local date) in
# ~/.config/github-app/bug-loop-wakes; a new day, or a missing or bad file, means 0. It rises by 1 only
# after the mint and before the claim (a failed write claims nothing; a lost race may burn one). The cap is 10, or the integer in ~/.config/github-app/bug-loop-wake-cap; a
# cap file that exists but isn't a plain non-negative integer, or is 0, means no wakes.
set -euo pipefail
inbox=~/host-tools/support-inbox
lock=~/.hermes/scripts/job-lock.sh
"$lock" take bug-loop || { echo '{"wakeAgent": false}'; exit 0; }
trap '"$lock" release' EXIT
work=$(python3 "$inbox" list)
[ -n "$work" ] || { echo '{"wakeAgent": false}'; exit 0; }

state=~/.config/github-app/bug-loop-wakes
capfile=~/.config/github-app/bug-loop-wake-cap
today=$(date +%F)
cap=10
if [ -e "$capfile" ]; then
  cap=$(head -n 1 "$capfile" 2>/dev/null || true)
  [[ "$cap" =~ ^[0-9]+$ ]] || cap=0
  cap=$((10#$cap))
fi
count=0
read -r day n <"$state" 2>/dev/null || true
if [ "${day:-}" = "$today" ] && [[ "${n:-}" =~ ^[0-9]+$ ]]; then count=$((10#$n)); fi
if [ "$count" -ge "$cap" ]; then
  echo "bug-loop: daily wake cap reached ($count of $cap), skipping" >&2
  echo '{"wakeAgent": false}'
  exit 0
fi

# Revoke on any exit before the agent wakes: a run that never starts ends no session for the hook.
trap '~/.hermes/agent-hooks/revoke-gh-token.sh --now || true; "$lock" release' EXIT
~/.hermes/scripts/mint-gh-token.sh write

# Count the wake before the claim: a failed write stops the run with nothing claimed. A lost claim
# race may burn one count.
mkdir -p "$(dirname "$state")"
echo "$today $((count + 1))" >"$state.tmp"
mv "$state.tmp" "$state"

out=$(python3 "$inbox" claim-next)
[ -n "$out" ] || { echo '{"wakeAgent": false}'; exit 0; }
id=$(sed -n 's/^claimed //p' <<<"$out")
subject=$(sed -n 's/^subject\t//p' <<<"$out")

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
