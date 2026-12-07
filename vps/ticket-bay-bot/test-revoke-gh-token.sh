#!/usr/bin/env bash
# Tests for revoke-gh-token.sh and pr-triage-pre.sh's revoke, against a throwaway home and a fake curl
# that records the request and answers $FAKE_CODE. Run: bash vps/ticket-bay-bot/test-revoke-gh-token.sh
set -u
D=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
pass=0 fail=0
mkdir -p "$T/bin"
cat > "$T/bin/curl" <<'SH'
#!/usr/bin/env bash
# The webhook ping posts to a URL; the revoke asks for a status code.
case "$*" in *hooks.example*) cat > "$T/ping"; exit 0 ;; esac
{ echo "argv: $*"; echo "stdin: $(cat)"; } > "$T/req"
printf '%s' "${FAKE_CODE:-204}"
SH
cat > "$T/bin/gh" <<'SH'
#!/usr/bin/env bash
[ -n "${FAKE_GH_FAIL:-}" ] && exit 1
echo "${FAKE_OPEN:-0}"
SH
chmod +x "$T/bin/curl" "$T/bin/gh"

setup() {
  rm -rf "$T/home" "$T/req" "$T/ping"; H=$T/home
  mkdir -p "$H/.config/gh" "$H/.config/github-app" "$H/.config/agent-notify" "$H/.hermes/scripts" "$H/.hermes/agent-hooks"
  echo https://hooks.example/x > "$H/.config/agent-notify/webhook"
  printf 'github.com:\n    oauth_token: ghs_secret123\n    user: ticket-bay-bot[bot]\n' > "$H/.config/gh/hosts.yml"
  cp "$D/job-lock.sh" "$H/.hermes/scripts/"
  cp "$D/revoke-gh-token.sh" "$H/.hermes/agent-hooks/" && printf '#!/bin/sh\n' > "$H/.hermes/scripts/mint-gh-token.sh"
  chmod +x "$H/.hermes/scripts/mint-gh-token.sh"
}
# Bug-loop setup: a fake inbox and a mint that both append to one call-order log.
bugsetup() {
  setup; rm -f "$T/calls"; mkdir -p "$H/host-tools" "$H/mail"
  printf '#!/bin/sh\necho mint >> "$T/calls"\n[ -z "$FAKE_MINT_FAIL" ]\n' > "$H/.hermes/scripts/mint-gh-token.sh"
  cat > "$H/host-tools/support-inbox" <<'PY'
import os, sys
log = open(os.environ["T"] + "/calls", "a")
cmd = sys.argv[1]
log.write(cmd + "\n")
if cmd == "list" and os.environ.get("FAKE_LIST_FAIL"):
    sys.exit(1)
if cmd == "list" and not os.environ.get("FAKE_EMPTY"):
    print("7\tHello there")
elif cmd == "claim-next" and not os.environ.get("FAKE_LOST"):
    print("claimed 7\nsubject\tHello there")
elif cmd == "read":
    print("the body")
PY
}
bug() { out=$(HOME=$H PATH=$T/bin:$PATH T=$T bash "$D/bug-loop-pre.sh" 2>&1); rc=$?; }
run() { out=$(printf '%s' "$1" | HOME=$H PATH=$T/bin:$PATH T=$T bash "$D/revoke-gh-token.sh" 2>&1); rc=$?; }
pre() { out=$(HOME=$H PATH=$T/bin:$PATH T=$T bash "$D/pr-triage-pre.sh" 2>&1); rc=$?; }
check() { local name=$1; shift; if "$@"; then echo "ok   $name"; pass=$((pass + 1)); else echo "FAIL $name"; echo "     output: ${out:-<none>} (exit $rc)"; fail=$((fail + 1)); fi; }
hosts=$T/home/.config/gh/hosts.yml
cron='{"hook_event_name":"on_session_end","session_id":"s","extra":{"platform":"cron"}}'

setup; run "$cron"
check "a cron run's token is revoked" eval 'grep -q "DELETE" "$T/req" && grep -q "https://api.github.com/installation/token" "$T/req" && grep -q "stdin: Authorization: token ghs_secret123$" "$T/req" && [ $rc = 0 ]'
check "the gh login is emptied" eval '[ ! -s "$hosts" ]'
check "the token is not in curl's argv" eval '! grep "^argv:" "$T/req" | grep -q ghs_secret123'

setup; run '{"hook_event_name":"on_session_end","extra":{"platform":"discord"}}'
check "a chat turn leaves the token alone" eval '[ ! -e "$T/req" ] && grep -q ghs_secret123 "$hosts" && [ $rc = 0 ]'

setup; run 'not json'
check "a payload it can't read leaves the token alone" eval '[ ! -e "$T/req" ] && [ $rc = 0 ]'

setup; : > "$hosts"; run "$cron"
check "no token: nothing sent" eval '[ ! -e "$T/req" ] && [ $rc = 0 ]'

setup; printf 'github.com:\n    oauth_token: ghs_secret123  \r\nusers:\n    x:\n        oauth_token: ghs_other\n' > "$hosts"; run "$cron"
check "first token only, trailing space and CR dropped" eval 'grep -qxF "stdin: Authorization: token ghs_secret123" "$T/req"'

# GitHub's newer App tokens are about 390 characters and carry '.' and '-' (seen 2026-11-23).
# Built here, never written out: the shape seen on the VPS, 390 characters with dots and dashes.
seg=$(printf 'aB3-x_Y9%.0s' {1..16}); long=ghs_$seg.$seg.$seg
setup; printf 'github.com:\n    oauth_token: %s\n' "$long" > "$hosts"; run "$cron"
check "a long App token with '.' and '-' is revoked" eval '[ ${#long} = 390 ] && grep -qxF "stdin: Authorization: token $long" "$T/req" && [ ! -s "$hosts" ] && [ $rc = 0 ]'

# Neither the mint nor gh writes quotes or comments: any of these is kept and reported, never sent.
# en_US.UTF-8 where it exists: there 'é' can fall inside [A-Za-z] unless the script forces LC_ALL=C.
loc=C.UTF-8; locale -a 2>/dev/null | grep -qix 'en_US.utf-\?8' && loc=$(locale -a | grep -ix 'en_US.utf-\?8' | head -1)
for junk in 'ghs_secret123,' 'ghs_secret123}' 'ghs_secrét123' 'ghs_secret123 junk' 'ghs_secret123"x' \
    '"ghs_secret123"' "'ghs_secret123'" 'ghs_secret123 # note' $'ghs_secret123\t# note' '# none'; do
  setup; printf 'github.com:\n    oauth_token: %s\n' "$junk" > "$hosts"; LC_ALL=$loc FAKE_CODE=401 run "$cron"
  check "an unusual value ($junk) is kept, not sent" eval '[ ! -e "$T/req" ] && [ $rc = 1 ] && grep -qF -- " $junk" "$H/.config/github-app/unrevoked-tokens"'
done

setup; printf 'github.com:\n    oauth_token: gho_usertoken\n' > "$hosts"; run "$cron"
check "a token that isn't the App's is kept host-side, not sent" eval '[ ! -e "$T/req" ] && [ ! -s "$hosts" ] && [ $rc = 1 ] && grep -q gho_usertoken "$H/.config/github-app/unrevoked-tokens"'

for c in 500 000; do
  setup; FAKE_CODE=$c run "$cron"
  check "revoke fails ($c): login emptied, token kept host-side, owner pinged" eval '[ ! -s "$hosts" ] && grep -q " ghs_secret123$" "$H/.config/github-app/unrevoked-tokens" && [ $rc = 1 ] && grep -q "answered $c" <<<"$out" && grep -q "answered $c" "$T/ping"'
done

setup; FAKE_CODE=500 run "$cron"; printf 'github.com:\n    oauth_token: ghs_second\n' > "$hosts"; FAKE_CODE=500 run "$cron"
check "a second failed revoke keeps the first token too" eval '[ "$(grep -c ghs_ "$H/.config/github-app/unrevoked-tokens")" = 2 ]'

setup; FAKE_CODE=401 run "$cron"
check "an already-dead token is fine" eval '[ ! -s "$hosts" ] && [ $rc = 0 ]'

setup; ino=$(ls -i "$hosts" | awk "{print \$1}"); run "$cron"
check "the file is truncated in place, not replaced" eval '[ "$(ls -i "$hosts" | awk "{print \$1}")" = "$ino" ]'

setup; FAKE_OPEN=0 pre
check "triage with no open PR skips the agent and revokes" eval 'grep -q wakeAgent <<<"$out" && grep -q DELETE "$T/req" && [ ! -s "$hosts" ]'

setup; printf '#!/bin/sh\nexit 1\n' > "$H/.hermes/scripts/mint-gh-token.sh"; pre
check "triage with a failed mint still revokes what's there" eval '[ $rc != 0 ] && grep -q DELETE "$T/req"'

setup; FAKE_GH_FAIL=1 pre
check "triage failing after the mint still revokes" eval '[ $rc != 0 ] && grep -q DELETE "$T/req"'

setup; FAKE_OPEN=2 pre
check "triage with open PRs keeps the token for the agent" eval 'grep -q "OPEN PULL REQUESTS: 2" <<<"$out" && [ ! -e "$T/req" ] && grep -q ghs_secret123 "$hosts"'

bugsetup; FAKE_MINT_FAIL=1 bug
check "bug loop: a failed mint claims nothing, writes nothing, pings nothing" eval '[ $rc != 0 ] && ! grep -q claim-next "$T/calls" && ! ls "$H"/mail/*.txt >/dev/null 2>&1 && [ ! -e "$T/ping" ]'

bugsetup; FAKE_EMPTY=1 bug
check "bug loop: an empty inbox mints, claims and pings nothing" eval 'grep -q wakeAgent <<<"$out" && [ $rc = 0 ] && ! grep -q "mint\|claim-next" "$T/calls" && [ ! -e "$T/ping" ]'

bugsetup; bug
check "bug loop: mint comes before claim, then the ping and the email file" eval '[ "$(grep -v "^list$" "$T/calls" | head -2 | tr "\n" " ")" = "mint claim-next " ] && grep -q "Hello there" "$T/ping" && grep -q "EMAIL FILE: /opt/mail/7.txt" <<<"$out" && [ ! -e "$T/req" ]'

bugsetup; FAKE_LOST=1 bug
check "bug loop: a lost claim race revokes the token and pings nothing" eval 'grep -q wakeAgent <<<"$out" && [ $rc = 0 ] && grep -q DELETE "$T/req" && [ ! -e "$T/ping" ]'

bugsetup; FAKE_LIST_FAIL=1 bug
check "bug loop: a failing list is an error, not an empty inbox" eval '[ $rc != 0 ] && ! grep -q wakeAgent <<<"$out" && ! grep -q "^mint$" "$T/calls"'

# The job lock.
lockd=$T/home/.config/github-app/job-lock
held() { mkdir -p "$lockd"; printf '%s %s\n' "$1" "$2" > "$lockd/info"; }
now=$(date +%s)

bugsetup; held pr-triage "$now"; cp "$hosts" "$T/hosts.before"; bug
check "bug loop: a lock held by triage skips quietly, touching nothing" eval '[ "$out" = "{\"wakeAgent\": false}" ] && [ $rc = 0 ] && [ ! -e "$T/calls" ] && [ ! -e "$T/req" ] && [ ! -e "$T/ping" ] && cmp -s "$hosts" "$T/hosts.before" && grep -q "^pr-triage " "$lockd/info"'

setup; held bug-loop "$now"; cp "$hosts" "$T/hosts.before"; FAKE_OPEN=2 pre
check "triage: a lock held by the bug loop skips, no mint, no revoke" eval '[ "$out" = "{\"wakeAgent\": false}" ] && [ $rc = 0 ] && [ ! -e "$T/req" ] && cmp -s "$hosts" "$T/hosts.before" && grep -q "^bug-loop " "$lockd/info"'

setup; held bug-loop $((now - 3601)); FAKE_OPEN=2 pre
check "triage: a lock over an hour old is taken over" eval 'grep -q "OPEN PULL REQUESTS" <<<"$out" && grep -q "^pr-triage " "$lockd/info"'
bugsetup; held pr-triage $((now - 3601)); bug
check "bug loop: a lock over an hour old is taken over" eval 'grep -q "EMAIL FILE" <<<"$out" && grep -q "^bug-loop " "$lockd/info"'

bugsetup; FAKE_EMPTY=1 bug
check "lock: bug loop empty inbox leaves none" eval '[ ! -e "$lockd" ]'
bugsetup; FAKE_MINT_FAIL=1 bug
check "lock: bug loop failed mint leaves none" eval '[ ! -e "$lockd" ]'
bugsetup; FAKE_LOST=1 bug
check "lock: bug loop lost claim leaves none" eval '[ ! -e "$lockd" ]'
setup; FAKE_OPEN=0 pre
check "lock: triage with no open PR leaves none" eval '[ ! -e "$lockd" ]'
setup; printf '#!/bin/sh\nexit 1\n' > "$H/.hermes/scripts/mint-gh-token.sh"; pre
check "lock: triage failed mint leaves none" eval '[ ! -e "$lockd" ]'

bugsetup; bug
check "lock: a woken bug loop keeps it" eval 'grep -q "^bug-loop " "$lockd/info"'
setup; FAKE_OPEN=2 pre
check "lock: a woken triage keeps it" eval 'grep -q "^pr-triage " "$lockd/info"'

setup; held bug-loop "$now"; run "$cron"
check "lock: the hook releases it on a cron session end" eval '[ ! -e "$lockd" ]'
setup; held bug-loop "$now"; run '{"hook_event_name":"on_session_end","extra":{"platform":"discord"}}'
check "lock: a chat session end leaves it" eval '[ -e "$lockd/info" ]'

setup; mkdir -p "$lockd"; HOME=$H bash "$D/job-lock.sh" take x; r1=$?; touch -t 202001010000 "$lockd"; HOME=$H bash "$D/job-lock.sh" take x; rc=$?
check "lock: a directory without info is fresh, then stale by its mtime" eval '[ $r1 = 1 ] && [ $rc = 0 ] && grep -q "^x " "$lockd/info"'

# Daily wake cap
ws=$T/home/.config/github-app/bug-loop-wakes
wc=$T/home/.config/github-app/bug-loop-wake-cap
today=$(date +%F)
seed() { mkdir -p "$H/.config/github-app"; printf '%s\n' "$1" > "$ws"; }
bugsetup; bug
check "cap: a wake from no file writes today and 1" eval 'grep -q "EMAIL FILE" <<<"$out" && [ "$(cat "$ws")" = "$today 1" ]'
bugsetup; seed "$today 4"; bug
check "cap: a wake raises a seeded count by 1" eval 'grep -q "EMAIL FILE" <<<"$out" && [ "$(cat "$ws")" = "$today 5" ]'
bugsetup; seed "$today 10"; bug
check "cap: at the cap, no wake, no mint, no claim, no ping, no lock, count kept" eval 'grep -qxF "{\"wakeAgent\": false}" <<<"$out" && grep -qi "cap" <<<"$out" && [ $rc = 0 ] && ! grep -q "mint\|claim-next" "$T/calls" && [ ! -e "$T/ping" ] && [ ! -e "$lockd" ] && [ "$(cat "$ws")" = "$today 10" ]'
bugsetup; seed "$today 10"; out=$(HOME=$H PATH=$T/bin:$PATH T=$T bash "$D/bug-loop-pre.sh" 2>/dev/null); rc=$?
check "cap: stdout at the cap is exactly the no-wake line" eval '[ "$out" = "{\"wakeAgent\": false}" ]'
bugsetup; seed "2000-01-01 10"; bug
check "cap: a count from another day resets and wakes" eval 'grep -q "EMAIL FILE" <<<"$out" && [ "$(cat "$ws")" = "$today 1" ]'
bugsetup; FAKE_EMPTY=1 seed "$today 3"; FAKE_EMPTY=1 bug
check "cap: an empty inbox leaves the count alone" eval '[ "$(cat "$ws")" = "$today 3" ]'
bugsetup; FAKE_EMPTY=1 bug
check "cap: an empty inbox writes no count file" eval '[ ! -e "$ws" ]'
bugsetup; seed "$today 3"; FAKE_MINT_FAIL=1 bug
check "cap: a failed mint leaves the count alone" eval '[ "$(cat "$ws")" = "$today 3" ]'
bugsetup; seed "$today 3"; FAKE_LOST=1 bug
check "cap: a lost claim may burn one count" eval '[ "$(cat "$ws")" = "$today 4" ]'
bugsetup; mkdir -p "$H/.config/github-app/bug-loop-wakes.tmp"; bug
check "cap: a failed count write claims nothing and releases lock and token" eval '[ $rc != 0 ] && ! grep -q claim-next "$T/calls" && [ ! -e "$lockd" ] && grep -q DELETE "$T/req" && [ ! -e "$T/ping" ]'
bugsetup; seed "$today 3"; FAKE_LIST_FAIL=1 bug
check "cap: a failed list leaves the count alone" eval '[ "$(cat "$ws")" = "$today 3" ]'
bugsetup; seed "$today garbage"; bug
check "cap: a non-numeric count means 0" eval 'grep -q "EMAIL FILE" <<<"$out" && [ "$(cat "$ws")" = "$today 1" ]'
for c in "abc" "" "0" "-1" "1.5"; do
  bugsetup; mkdir -p "$H/.config/github-app"; printf '%s\n' "$c" > "$wc"; bug
  check "cap: a cap file of '$c' wakes nothing" eval '! grep -q "EMAIL FILE" <<<"$out" && grep -q wakeAgent <<<"$out" && ! grep -q "mint" "$T/calls"'
done
bugsetup; seed "$today 9"; bug
check "cap: no cap file uses the default of 10" eval 'grep -q "EMAIL FILE" <<<"$out"'
bugsetup; mkdir -p "$H/.config/github-app"; echo 2 > "$wc"; seed "$today 1"; bug
check "cap: a cap file of 2 lets the second wake through" eval 'grep -q "EMAIL FILE" <<<"$out" && [ "$(cat "$ws")" = "$today 2" ]'
bugsetup; echo 2 > "$wc"; seed "$today 2"; bug
check "cap: a cap file of 2 stops the third" eval '! grep -q "EMAIL FILE" <<<"$out" && ! grep -q mint "$T/calls"'

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
