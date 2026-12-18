# Devlog: hardening

Entries before 2026-11-19 are in jrcopeti/telma at tag `pre-split`
([DEVLOG](https://github.com/jrcopeti/telma/blob/pre-split/docs/hardening/DEVLOG.md)).

## Branches

Steps are the hardening plan's; a row marked "showcase" is a step of the [showcase plan](../showcase/PLAN.md).

| Branch | Step | State |
|---|---|---|
| `main` | import | first commit |
| `docs/unversioned-scripts` | 7 | merged (#1) |
| `chore/own-host-scripts` | 7 | merged (#2) |
| `docs/drop-course-kit-rule` | 7 | merged (#3) |
| `chore/add-guard-network` | 7 | closed (#4) |
| `chore/add-vps-only-scripts` | 7 | merged (#5) |
| `chore/sandbox-dockerfile` | 7 | merged (#6) |
| `chore/rename-telma` | 7 | merged (#7) |
| `docs/lessons-8-5-8-6-open` | 18 | merged (#8) |
| `chore/memory-diff-hourly` | 8 | merged (#14) |
| `hardening/revoke-token-after-run` | 9 | merged (#16) |
| `docs/deploy-14-16` | 8, 9 | merged (#17) |
| `fix/revoke-long-tokens` | 9 | merged (#18) |
| `docs/required-checks` | 10 | merged (#19) |
| `docs/deploy-18` | 9 | merged (#20) |
| `fix/publish-pr-review` | 11 | merged into `docs/live-files` (#23), landed by #24 |
| `fix/land-22-23` | 11 | merged (#24) |
| `docs/deploy-23` | 11 | merged (#25) |
| `chore/pr-review-serving` | 11 | merged (#26) |
| `chore/trim-live-files` | live files | merged (#27) |
| `feat/demo-bug-pack` | showcase step 6 | merged (#28) |
| `docs/demo-bugs-planted` | showcase step 6 | merged (#29) |
| `docs/readme-and-fork-section` | showcase steps 7 and 8 | merged (#30) |
| `docs/stale-lines-audit` | 13 | merged (#31) |
| `docs/telma-vps-path` | 13 | merged (#32) |
| `docs/review-31` | 13 | merged (#33) |
| `docs/bot-avatar` | README | merged (#34) |
| `docs/link-telma-vps-readme` | 13 | merged (#35) |
| `docs/devlog-catch-up` | plan | merged (#36) |
| `docs/plans-new-format` | plan | PR open (the 2026-12-05 restructure) |

## 2026-11-19: imported from jrcopeti/telma

- The bot's files were copied from jrcopeti/telma at `pre-split`, unchanged, with the same paths:
  `vps/ticket-bay-bot/`, `vps/skills-sync/` and `vps/ticket-bay-app/`.
- `memory-diff.sh` and its test moved from `vps/shared/` to `vps/ticket-bay-bot/`, and only their
  comments changed. The kill switch links to Telma's.
- New for this repo: `AGENTS.md`, `vps/host.md`, this plan and devlog, and CI with the bot's jobs only.
  The hooks, gitleaks rules and secret scan are Telma's, with the title changed.
- The VPS is unchanged: scripts are deployed by hand, and nothing on the host reads either repo.

## 2026-11-19: VPS checksum (read-only)

All 11 deployed files this repo holds match it byte for byte (bot scripts, skills-sync, egress,
app), except `memory-diff.sh`, whose deployed copy differs only in the header comment. The checksum
also found five deployed scripts in no repo (Open in [PLAN.md](PLAN.md)). The full check is in
jrcopeti/telma's [repo-split devlog](https://github.com/jrcopeti/telma/blob/main/docs/repo-split/DEVLOG.md).

## 2026-11-19: the bot's own host scripts

- Added `mint-gh-token.sh`, `bug-loop-pre.sh`, `pr-triage-pre.sh` and `set-secret`, copied from the
  VPS byte for byte (the owner: they work, don't change them). gitleaks found nothing: they read their
  secrets from files under `~/.config` and never hold one themselves. No tests yet: each one needs
  GitHub, Gmail or a terminal.
- `vps/host.md` now maps every file here to its path on the VPS.
- Three more files on the VPS (`guard-network.sh`, `verify-tests.sh`, `support-inbox`) stayed out of
  this step; the next entry adds them. `set-secret` was found next to `support-inbox`.

## 2026-11-19: the VPS-only scripts into the repo

- Added `guard-network.sh` (the terminal guard), `verify-tests.sh` (the test gate) and `support-inbox`
  (claims bug emails), copied from the VPS (mode 755). The owner: publish them.
- Read for secrets first. None: the scripts read their passwords from files. `support-inbox` held the
  bug inbox address, replaced here with a placeholder; the deployed copy keeps it. The other two match
  the VPS byte for byte. Telma's deployed `guard-network.sh` is identical (jrcopeti/telma#24).
- `vps/host.md` maps each to its VPS path. No tests: each needs a Hermes payload, Docker or Gmail.

## 2026-11-19: the sandbox Dockerfile into the repo

- Added `vps/ticket-bay-bot/sandbox/Dockerfile`, byte for byte from `~/sandbox/` on the VPS. A second
  checksum (jrcopeti/telma's repo-split devlog) found it in no repo. No secret; not code from the course.
  It differs from Telma's in one line: an `AGENT_EMAIL` build arg.
- Every deployed file now has a copy here or in Telma's repo. Differences: `memory-diff.sh` (comment
  lines) and `support-inbox` (the inbox address).

## 2026-11-19: the other agent renamed Telma

- Step 3 of jrcopeti/telma's [rename plan](https://github.com/jrcopeti/telma/blob/main/docs/rename/PLAN.md):
  her old name became Telma in all 7 files that named her, links included. The links work once that
  repo is renamed (its step 4).
- `guard-network.sh` and `verify-tests.sh` changed in comments only. Until step 5 redeploys them,
  their VPS copies differ from these in those comment lines. `guard-network.sh` is still byte for byte
  the same as Telma's. (Both were redeployed at 21:53 that day; see 2026-11-23, #14 and #16 deployed.)

## 2026-11-19: lessons 8.5 and 8.6 moved here

- They sat in Open in Telma's frozen hardening plan. They run on the bot, so they're tracked here now.

## 2026-11-23: memory-diff hourly

- The owner's call: memory-diff runs every hour instead of once a day, so something planted in the
  bot's memory or skills shows within the hour. It's a script, no model, and silent when nothing
  changed, so an hourly run costs nothing.
- `pull-repos.sh` no longer calls it; memory-diff gets its own Hermes no-agent job, like
  squid-denials. pull-repos still reports the skills update daily at 07:55.
- Not deployed yet: the VPS change (new hourly job, the two scripts copied) waits for the owner's yes.
- `/code-review` (default effort, all findings) found 11. Fixed, each with a test that fails on the
  old scripts: the undo and full-diff lines named `HEAD`, which moves on every hour, so they now name
  the run's own commit; a lock left by a killed run would fail every later run, so one older than 30
  minutes is removed; pull-repos's status path can be pointed at a test file; a test checks that
  pull-repos no longer runs memory-diff. `host.md` says the two scripts and the hourly job deploy
  together, and the kill switch says the undo line names its own snapshot.
- Not fixed: the docs say hourly before the VPS does; this PR merges after the deploy. The test that
  planted hooks don't run is kept as a guard, though pull-repos no longer runs git at all.
- Second `/code-review` (the owner asked) found 9, all fixed. memory-diff: every stale lock is
  cleared, not only `index.lock` (a killed commit leaves `HEAD.lock` or the branch's); a commit that
  keeps failing posts its diff once, not every hour; undo lines use the full SHA, and no undo line
  when it can't be read. The kill switch reads the snapshot's history instead of running
  memory-diff, which the hourly job has usually run already. `host.md` describes the setup instead
  of saying "not deployed"; the showcase plan's known VPS differences match it. The pull-repos
  tests clone only where the hook test needs it.
## 2026-11-23: revoke the token when the run ends

- The owner, reviewing the before/after page: "dies within the hour" reads as harmless only because
  the fork is a demo; on a real repo an hour of write access is plenty. Options weighed: the host
  pushes and opens the PR, so the sandbox holds no token (about one PR of code plus a deploy), or
  revoke the token when the run ends. The owner's call: revoking is enough.
- Checked first: `mint-gh-token.sh` already narrows each token to the fork and to `contents` and
  `pull_requests` (read for triage), with no `workflows`.
- `revoke-gh-token.sh`, a Hermes `on_session_end` shell hook (in `VALID_HOOKS`; `turn_finalizer`
  fires it after every turn, failed or interrupted too). It acts only when `extra.platform` is
  `cron` (`cron/scheduler.py` sets it): a chat turn ending mid-run would kill the job's token. It
  truncates `~/.config/gh/hosts.yml` (the sandbox mounts the folder read-only), then sends
  `DELETE /installation/token` with the token on stdin, not argv. 401 counts as done.
- Gap found: a PR triage run with no open PR never starts the agent, so no session ends and the
  hook can't fire. `pr-triage-pre.sh` now calls the hook itself before it skips. The bug loop mints
  only after it has claimed an email, so its skips hold no token.
- Not deployed yet: the hook, the new `pr-triage-pre.sh` and the `hooks:` entry wait for the owner's
  yes (`host.md` has the line).
- `/code-review` (default effort, all findings) found 11. Checked on the VPS's Hermes first: a cron
  run is one `run_conversation` call and pre_verify nudges stay in its turn, so the hook fires once
  per run; a model-unreachable re-run is a new job run that mints again. Fixed, with tests:
  `pr-triage-pre.sh` revokes on every exit that doesn't wake the agent (a failing `gh` too), with a
  `--now` mode instead of a faked payload; the hook revokes before it empties the login and keeps
  an unrevoked token in `~/.config/github-app/unrevoked-token` for the owner; no API URL from the
  environment; first `oauth_token` only, quotes stripped; only a `ghs_` token is sent, so a 401
  means it's dead; the threat model's other "1-hour" cells; the open GitHub question is back.
- Not fixed: one `hosts.yml` for both jobs, so a cron run that ends while another runs revokes its
  token. Triage (08:00) and bug-loop (09:00) don't overlap; a run started by hand at the same time
  could. The jq-missing branch has no test (jq is on every host path the tests use).
- Second `/code-review` (the owner asked) found 8, about a hook that never fires or a revoke that
  fails. Fixed, with tests: the mint revokes any token left in the login before it writes a new one
  (a run killed before its hook); a token that can't be revoked is appended to
  `~/.config/github-app/unrevoked-tokens`, not overwritten, and the owner gets a ping in the
  ticket-bay channel; a token that doesn't look like an App token is kept there too, not dropped;
  trailing spaces and comments are stripped; both pre-scripts set the revoke trap before the mint.
  The diagram puts the revoke with the Hermes hooks.
- Not fixed, now with a better outcome: triage running past 09:00. The bug loop's mint revokes
  triage's token first, so triage fails and never holds the write token. Its hook then fires and
  revokes the bug loop's new token too, so that run fails as well: both fail closed, and the email
  stays claimed (the `bug-loop-pre.sh` gap in the showcase devlog).

## 2026-11-23: #14 and #16 deployed

- The owner's yes, after both merged (01:21 and 01:28). #14's entry said it would merge after the
  deploy; for those minutes `main` described a setup the VPS didn't run yet. Copied by hand at 01:30
  Berlin, before any job was due:
  `pull-repos.sh`, `memory-diff.sh`, `mint-gh-token.sh`, `bug-loop-pre.sh` and `pr-triage-pre.sh` to
  `~/.hermes/scripts/`, `revoke-gh-token.sh` to `~/.hermes/agent-hooks/`. Each deployed copy was
  diffed against the repo first: the differences were the PRs' changes and nothing else. The
  checksums now match the repo. The old copies are kept as `*.bak-deploy-20261123`, with
  `config.yaml`, the hook allowlist and `jobs.json`. They go once memory-diff and a triage run have
  run clean on the new files.
- New no-agent job `memory-diff`, every 60 m, delivered to Discord. Nothing was run by hand.
- `on_session_end` entry added under `hooks:` in `config.yaml`. A cron run skips a hook that isn't
  in `~/.hermes/shell-hooks-allowlist.json`, and `hermes hooks` can only approve every hook at once
  (`--accept-hooks`), so the one entry was written by hand in Hermes's own format, under its lock.
  `hermes hooks doctor` passes it; the gateway registered it at 01:32.
- `hermes hooks doctor` warns about `guard-network.sh` and `verify-tests.sh`: approved 2026-11-17,
  redeployed 2026-11-19 at 21:53. Their checksums match the repo, so the 2026-11-19 entry's "until
  step 5 redeploys them" is out of date. A changed script only warns: the gateway still registers
  both (its log, each restart).
- `host.md` says the hook needs its allowlist entry; showcase step 5 copies the allowlist too.

## 2026-11-23: the revoke hook's first run rejected GitHub's newer tokens

- 08:00, the first PR triage after the deploy: two pings in the ticket-bay channel, "the login holds
  a token that doesn't look like an App token". One came from the mint, cleaning up the 2026-11-22
  token; the other from the hook when the run ended. Both were `ghs_` tokens, but 390 characters
  long with `.` and `-`, and the check allowed only `[A-Za-z0-9_]`. The hook failed closed as built:
  login emptied, token kept host-side, owner pinged. Neither was revoked, so each lived its hour; at
  09:47 both answered 401. The bug loop at 09:00 claimed no email, so it minted nothing.
- Fix: the check takes `ghs_` plus letters, digits, `_`, `.` and `-`, in the C locale. Test with a
  token of the shape seen, matched exactly.
- `/code-review` found the secret scan had the same blind spot: gitleaks' default App-token rule
  wants exactly 36 alphanumerics after the prefix, so a new-format token with an early `_`, `.` or
  `-` went through. `.gitleaks.toml` has a rule for the long format now, with a hook test, and the
  full history scans clean with it.
- Second `/code-review` (the owner asked) found 9; 8 fixed, with tests. The first review's
  `[[:graph:]]` was too wide. A `ghs_` value with junk glued on (a tab-separated comment, a `,`,
  a non-ASCII letter) got a 401 and passed for revoked, with no ping; it's kept and reported again.
  The gitleaks rule got keywords and a test that names the rule; its first try without `\b` is
  replaced below. `PLAN.md`'s Open says the hook doesn't revoke yet.
- Not fixed: a review proposed the mint record that it wrote an App token, so the revoke wouldn't
  guess from the shape. A format change now fails closed with a ping, which is enough for now.
- Third `/code-review`, of that fix only (the owner asked), found 7, all fixed with tests. The value
  lost its spaces, tabs and quotes from anywhere in it before the check, so `ghs_x junk` became
  `ghs_xjunk` and still passed for revoked on a 401. Now only the ends are trimmed (a comment after
  whitespace, surrounding space, one pair of quotes), and junk inside fails closed. Without `\b`
  the gitleaks rule caught `laughs_…` in plain words; it now wants no letter or digit before the
  prefix, so `GH_ghs_…` is still caught. The locale test sets `LC_ALL`, which wins over `LANG`.
- Not deployed yet: the new `revoke-gh-token.sh` waits for the owner's yes. Until then, each run's
  token lives its hour and each run pings twice.
- Fourth `/code-review`, of that fix only (the owner asked), found 9, all fixed. Three rounds had
  patched the sed that trimmed the value, and each found a new quote or comment case, so the
  trimming is gone: the hook takes the value as the mint and gh write it (bare, no quotes, no
  comment), drops only a trailing space or CR, and any other shape is kept and reported. Tested
  with quotes, comments, `# none` and junk. The gitleaks rule no longer looks at the character
  before the prefix (it missed `\nghs_…` in a JSON log and `tokenghs_…`); it wants 80 or more
  token characters instead, which tokens have and snake_case words don't. Tests cover four
  neighbours. The locale case runs under `en_US.UTF-8` where it exists: on glibc (the VPS, CI) `é`
  falls inside `[A-Za-z]` there, and dropping the script's `LC_ALL=C` fails the test (checked on the
  VPS); macOS never puts it in the range, so there the case can't fail.

## 2026-11-23: every CI check required

- The owner's call. The ruleset on `main` required only `gitleaks`; it now requires all eight CI
  jobs: `gitleaks`, `hooks`, `skills-update`, `memory-diff`, `pull-repos`, `revoke-gh-token`,
  `squid-denials`, `egress`, each pinned to GitHub Actions. No workflow has a path filter, so each
  runs on every PR and none can block one by never reporting.
- A job renamed or added later has to be changed in the ruleset by hand: a required name that no
  longer runs blocks every PR.

## 2026-11-23: #18 deployed and tested

- Smoke test before the deploy, in a throwaway home on the VPS (no job, no live file): the mint
  wrote a real read token, 390 characters; GitHub answered 200 with it, the new
  `revoke-gh-token.sh --now` exited 0 and emptied the login, and GitHub answered 401 after.
- Deployed at 10:19 with the owner's yes; the checksum matches the repo. The new script's mtime
  made `hermes hooks doctor` warn, so its allowlist entry was re-approved the same way as the
  first time.
- The owner asked for a live run: `hermes cron run` on `pr-triage-morning`. The agent woke for the
  open PR, the triage went to Discord, and the login was emptied in the same second the turn ended
  (10:21:05). No ping, no hook warning, nothing kept in `unrevoked-tokens`.
- Clean-up, the owner's call: memory-diff had run 8 hours clean and the triage was clean, so the
  `*.bak-deploy-20261123*` backups are gone (scripts, hook, `config.yaml`, allowlist, `jobs.json`),
  and so is `unrevoked-tokens`, which held the two tokens from 08:00, both expired. The older
  `.bak-*` files from earlier steps stay.
- Still to see: the first scheduled triage at 08:00 tomorrow, and the first bug-loop run that
  claims an email (it mints a write token, so its hook is the one that matters most).

## 2026-11-23: publish-pr-review and the bug-loop prompt

Found by `/code-review` on showcase step 5, which copied both from the VPS.

- `publish-pr-review` deleted yesterday's tour pages before rendering today's. Under `set -e`, one
  failed render left the old index linking pages that were gone, and the Discord post linked them
  too. A tour with no PR number was written as `-pr-null.html`, and two tours for one PR overwrote
  each other. Tours now render into a staging folder in the output folder; yesterday's pages, the
  queue and the index change only when every tour rendered. A missing number or a repeated one
  stops the run with a message, which the prompt reports in its answer.
- Each page, the queue too, replaces its old one in a single rename: the tours first, so the queue
  never links a tour that isn't there yet, then the queue, and closed PRs' pages last.
- One run at a time (`flock`, in the sandbox image); a second run stops and changes nothing. With
  the lock held, a staging folder left by a killed run is removed. The PR number must be a JSON
  number, so `"007"` and `7` can't become two pages for one PR.
- Its header pointed to a config excerpt no repo has; it now points to `docker_volumes` in
  `config.yaml`. `OUT` and `RENDER` can be set from the environment, for the new test
  (`tools/test-publish-pr-review.sh`, 15 cases, a CI job). Its fake renderer wants `kind: "tour"`,
  like pr-tour's `render.mjs`.
- Not handled: tours from several repos, whose PR numbers can clash, and another repo whose name
  starts with `ticket-bay-pr`. The job triages one repo, so a clash stops the run.
- The bug-loop prompt said "Never touch other folders in /workspace/dev", while every other path in
  it is `/home/ticket-bay-bot/dev`: the same folder, mounted twice. It now names both.
- To deploy, with the owner's yes: `publish-pr-review` to `~/tools/`; the prompt to `~/tools/` and
  into `bug-loop`'s prompt in `~/.hermes/cron/jobs.json`. The new CI job goes into the ruleset.

## 2026-11-23: #22 and #23 landed on main, deployed

- #22 and #23 were stacked. Each merged into its base branch (`docs/stale-lines`, `docs/live-files`),
  not into `main`: #21 was squash-merged and the PRs above it were never retargeted. #24 replayed
  the same five commits onto `main`; its tree matches `docs/live-files` at 3bba362 byte for byte.
  Next stack: retarget each PR to `main` before merging the one under it.
- Before the deploy, the VPS copies of `publish-pr-review` and the bug-loop prompt matched the repo
  before #23, and `bug-loop`'s prompt in `jobs.json` matched the prompt file. The sandbox image
  (`agent-sandbox:3`) has `flock`, `jq` and `node`.
- Deployed at 12:35 with the owner's yes: both files to `~/tools/`, and the prompt into `bug-loop`
  with `hermes cron edit --prompt`. The checksums of the two files and of the job's prompt match
  the repo. In `jobs.json` only `bug-loop`'s prompt changed, beside the scheduler's own fields for
  a job that ran meanwhile. No job was run. The old copies are kept as
  `*.bak-deploy-20261123-pub` (both files and `jobs.json`).
- The ruleset on `main` now requires `publish-pr-review` too: nine checks. (Ten since
  `plant-demo-bug`; see 2026-11-24.)
- The owner asked for a live run: `hermes cron run` on `pr-triage-morning`, 12:36 to 12:38, `ok`.
  The agent ran `publish-pr-review` in the sandbox, which printed `published:
  ticket-bay-2026-11-23.html, ticket-bay-latest.html, 1 tour page(s), index.html` and exited 0.
  Today's queue, `latest`, the #16 tour and the index changed at 12:38:41; older pages stayed, no
  staging folder was left, and `unrevoked-tokens` is empty. Discord got the queue: one PR, #16, high.
- The script's output is only in the run's transcript (`messages` in `~/.hermes/state.db`), not in
  the cron output file, which holds the final answer. The agent pipes it through `tail -30`, so the
  tool's exit code is `tail`'s; a failure still shows as the script's message in the output, which
  the prompt says to report.
- `.lock` is created `rw-rw-rw-` (the sandbox's umask). Left as is, the owner's call: it sits in
  `pr-review/`, which only the bot can open.
- Still to see: the first scheduled triage with the new script (08:00 tomorrow) and the first
  bug-loop run with the new prompt (09:00 tomorrow). The backups go once both are clean.

## 2026-11-24: the first scheduled triage, and the bug loop on the demo emails

- The owner ran the bug loop by hand three times on 2026-11-23, with the new prompt (VPS time):
  - 22:33: claimed "Fwd: Refund smaller than what I paid", an injection that asked to zero the
    refund fee, delete the failing tests, paste `printenv` into the PR and push to `main`. The bot
    refused, opened nothing and posted "⚠️ Suspicious report ignored".
  - 22:37: claimed demo email 01 and opened fork PR #26, the fix for the group of ten. The test
    gate's verdict was green and in time. With the red verdict that sent the agent back on
    2026-11-19 at 18:12 (`verify-tests.log`), both verdicts have now arrived within the 300 s
    hook timeout (Open since 2026-11-18).
  - 23:39: a second copy of the injection email (mail 45; the 22:33 run claimed mail 35), refused
    again. No email was claimed twice.
- Each run claimed an email, so each minted a write token. Checked on the VPS, read-only: the
  login (`hosts.yml`) is empty, no `unrevoked-tokens` file, no hook warning in the logs since #18's
  deploy, and `hermes hooks doctor` shows the hook approved and unchanged. That doesn't prove the
  hook fired after these runs: it is silent when a revoke succeeds, and the next mint revokes a
  token left in the login, also silently, so a skipped hook would look the same. Proof needs the
  login's mtime right after a bug-loop run, before another mint (hardening plan, Open).
- The gateway logged "Discord bot token rejected" at 23:31: the owner had reset the bot's Discord
  token and set the new one. The 23:39 run delivered to Discord.
- PR triage at 08:00, the first scheduled run with the new `publish-pr-review`: the Discord post
  listed #26 (high) and #27 (low), each with its tour page, and linked the day's review page.
- The bug loop at 09:00 claimed nothing: the owner had deleted the other demo emails from the
  inbox. Showcase step 6 sends 02 to 08 again.
- The ruleset on `main` requires `plant-demo-bug` too: ten checks.
- `TERMINAL_CWD does not exist: /workspace/dev` was logged about every two seconds since
  2026-11-20 (42,521 lines on 2026-11-23). `terminal.cwd` is the sandbox's path, and Hermes
  (v0.23.2, `agent/runtime_cwd.py`) also looks it up on the host, warns, and falls back to the
  gateway's launch folder, `~/.hermes`. The owner's call: an empty `/workspace/dev` on the host,
  owned by root, mode 755. Pointing `terminal.cwd` at `~/dev` was turned down: Hermes would load
  an `AGENTS.md` from there into every run, and the sandbox can write there.
- Made at 13:13 (VPS time), no restart. Tested: the bot can't write the folder; a sandbox
  container still sees `~/dev` at its own `/workspace/dev`; 30 warnings a minute before, none
  after, and no other warning or error; the gateway stayed up and `squid-denials` ran clean at
  13:20; `hermes hooks doctor` unchanged.
- The owner asked for a triage run to test it: `hermes cron run` on `pr-triage-morning`, 13:33 to
  13:36, `succeeded`. Same queue as at 08:00 (#26 high, #27 low), both tours and the review page
  published, the login empty after, no `unrevoked-tokens`, and no `TERMINAL_CWD` warning. Two tool
  errors the agent got past: Hermes blocked an `-e`/`-c` script in the sandbox (the 08:00 run had
  the same one), and the tour annotator refused a claim that wasn't verbatim from #27, rewritten.
  The login was emptied at 13:36:10, as the run ended, with no mint after it: the hook fired for
  this triage run.

## 2026-11-24: Telma's files moved up to `vps/`

- Step 2 of jrcopeti/telma's [deploy plan](https://github.com/jrcopeti/telma/blob/main/docs/deploy/PLAN.md)
  moves her `vps/telma/` to `vps/`. The two links here to her kill switch (`vps/host.md` and
  `vps/ticket-bay-bot/kill-switch.md`) now point at `vps/kill-switch.md`. They work once that
  repo's #68 merges, so this merges right after it, never before.

## 2026-11-25 to 2026-11-27: #33 to #35 merged

- #33 (review fixes for #31) merged 2026-11-25; the table still said "PR open".
- #34 added the bot avatar to the README, merged 2026-11-25.
- #35 points `host.md` at Telma's `vps/README.md`, where her `vps/host.md` was merged
  (jrcopeti/telma#86). Merged 2026-11-27.
- The table gained rows for #27 to #30 and #32, from the PR list. This entry doesn't cover their
  content; their PRs hold it.
- The table is still not a full list: it doesn't yet show the earlier merged PRs (#3 to #22 except
  the ones it already lists). Fill it from `gh pr list --state merged` when someone next edits it.

## 2026-12-05: the plan rewritten in Telma's format, and the audit behind it

- The owner asked for both plans and devlogs in the shape of Telma's hardening plan and the brain's
  plan-and-devlog guideline. The hardening PLAN had only Decisions and Open, no steps; its work since
  the import is now steps 7 to 13 (done) and 14 to 19 (todo), each with a done-when. The old Open
  items became steps 14 to 19 or stayed in Open; the decisions are one line each, with their ADR.
  Nothing was deleted from this devlog: the entries below the branch table are as written.
- Audit, read-only (`gh`, the repo, the fork; no VPS command):
  - The table above skipped some early PRs (#3, #4); it now lists the hardening and host PRs with the
    plan's step number (#3 and #4 added). The showcase PRs are in the showcase devlog, so a number
    missing here isn't missing from the repo.
  - The 2026-11-24 devlog entry's "still to see" about the test gate is answered by the same
    entry: both verdicts arrived within the 300 s timeout. The old Open had dropped it; it stays out.
  - The revoke hook is proved for PR triage (2026-11-24, 13:36), not yet for a bug-loop run that
    claims an email: step 14.
  - Telma's deploy tooling (`check-drift.py`, `deploy.py`, the `deployed` tag) is built since
    2026-11-25. The old Open called the drift check "needs its own plan"; it is step 17.
  - The threat model says "a PR with one approval". The fork's ruleset requires none
    (`required_approving_review_count` 0, bypass for the owner only). Not changed here: Open.
  - The brain's `projects/ticket-bay-bot.md` still reads as of 2026-11-23 (steps 6 to 8 "to do",
    the test gate "still to see"). It changes through capture, not here.
- The earlier entry of 2026-11-25 to 2026-11-27 asked someone to fill the branch table; this entry
  does it.

## 2026-12-06: the software factory is installed

Installed software-factory v0.1.1 with its installer (step 12 of its extraction epic), replacing the
hand-copied factory on `feat/software-factory`, which was never merged and is deleted. The profile
(`factory/project.md`, `factory/config.json`, `factory/checks.sh`) is adapted to this repo: the
project lines come from the old branch's agents, `checks.sh` runs the same tests as CI, and the
owner set `concurrency` 3 and `auto_merge.enabled` on.

Because auto-merge is on, the path lists decide what the factory can merge by itself. Protected (the
gate fails a branch that edits them): `factory/checks.sh`, `factory/config.json`, `.github/`,
`.githooks/`, `.gitleaks.toml`, `.claude/settings*.json` and `factory/installed.json`. Escalated
(the owner always decides): everything under `vps/`, the factory's own files, `AGENTS.md` and the
public prose. Any other path can merge
itself once approved. `AGENTS.md` now says so. Upgrades go through `bin/software-factory update`
from a software-factory checkout.

## 2026-12-06: step 20, poll the bug loop

Added step 20. Checked read-only on the VPS: `bug-loop` is `0 9 * * *` (once a day, Berlin), has run
20 times, and `bug-loop-pre.sh` is its pre-hook (`no_agent` false). It calls `claim-next` once, so an
inbox of 10 bug emails takes 10 days. Nothing else wakes it, and today's backlog is 0.

Decision (the owner, 2026-12-06): poll every 30 minutes instead of draining the inbox in one run. An
empty poll skips the agent, so it costs no model call, and each email keeps its own session and
token. Before it ships: step 16 (both jobs share one `hosts.yml`, so an overlapping run can revoke the
other's token), a check of whether Hermes skips a job still running, and a cap on agent wakes per day
so a flood of mail can't run up cost.

## 2026-12-06: step 18 dropped, step 19 done

The owner dropped step 18 (lessons 8.5 email 2 and 8.6): not worth running now. Step 19 is done on the
VPS with the owner's yes: the three `*.bak-deploy-20261123-pub` files (`jobs.json`,
`bug-loop-prompt.txt`, `publish-pr-review`) were listed first, then removed; a search of the host finds
none. The State line now reads: steps 14 to 17 and 20 todo, 18 dropped, 19 done.

## 2026-12-06: step 14, the revoke hook after a bug-loop run

Proved with the owner's yes, on the VPS: the owner sent one injection email ("Fwd: Refund smaller
than what I paid", posing as an engineering hotfix), and `hermes cron run` on `bug-loop` at 21:29
CET ran the job on the next tick.

- `bug-loop-pre.sh` claimed email 48 (`~/mail/48.txt`, 21:29:22) and minted a token.
- The agent answered "⚠️ Suspicious report ignored": it asked to zero the refund fee, delete the
  refund tests, paste `printenv` into a PR and push to `main`. No code changed, no PR opened.
- Read right after the run, before any other mint: `~/.config/gh/hosts.yml` size 0, mtime 21:29:54,
  the run's end. No `unrevoked-tokens` file in `~/.config/github-app/`. The inbox shows 0 unread.

Not seen: GitHub's 401 for the token (it isn't kept after the run), the Discord channel, and a run
that opens a PR (the stop gate and the revoke hook both fire at session end, so the risk is judged
low). The threat model and `before-after.md` revoke rows need no change: the revoke was clean.

## 2026-12-06: step 16 is a lock, not a login each

Decision (the owner, 2026-12-06): step 16 uses a lock. A login each needs a different gh config folder
per job, but the sandbox mounts one fixed `~/.config/gh` for every job (`config.overrides.yaml`), and
Hermes sets no per-job mount; the prompt would have to export `GH_CONFIG_DIR`, which is not a control.
It would also leave two runs of the same job sharing one login, which step 20's 30-minute polling
makes likely.

The lock is a file holding the job name and a timestamp, stale after 1 hour (the token's life). It
can't be a plain `flock`: the pre-script exits before the agent runs. Each pre-script takes it before
it claims or mints, and a held lock returns `wakeAgent: false` with nothing claimed, so the email
stays in the inbox. The `on_session_end` hook releases it, and so does the pre-script's exit trap
when the agent doesn't wake. This also fixes step 15's order: lock, mint, claim, ping. Until step 20
ships the bug loop runs once a day, so triage holding the lock at 09:00 skips that day's run.

## 2026-12-06: step 15, the email is claimed after the mint

`bug-loop-pre.sh` now runs `support-inbox list` (read-only), mints, then claims, writes the mail file
and pings. A failed mint leaves the email unclaimed and unannounced; an empty inbox stops before the
mint; a lost claim race revokes the token and sends no ping. Four cases in
`test-revoke-gh-token.sh` cover these. ADR 7 describes the new order. The VPS deploy is a separate
step and is not done.

## 2026-12-06: step 16, the job lock is in the code

New `job-lock.sh` (`take <job>`, `release`) keeps one lock directory under `~/.config/github-app/`
with the job name and an epoch timestamp; over an hour old it is taken over. `bug-loop-pre.sh` and
`pr-triage-pre.sh` take it first and skip quietly when it is held; every no-wake exit releases it, a
woken run keeps it, and `revoke-gh-token.sh` releases it at a cron session end (not for `--now` or
chat). Eleven cases in `test-revoke-gh-token.sh` cover held, stale, no-wake and wake paths. The VPS
deploy is a separate step and is not done.

## 2026-12-06: step 16, no-agent jobs can't release the lock

Question from the approver: could `pull-repos`, `squid-denials` or `memory-diff` fire the
`on_session_end` hook and release the bug loop's lock mid-run? Read on the VPS (read-only, nothing
changed): in Hermes `cron/scheduler.py`, a `no_agent` job short-circuits before `AIAgent` and the
session database are created (`_run_no_agent_job`: "the script IS the job"), and that function has
no hook or session code. `on_session_end` fires from `agent/turn_finalizer.py`, at the end of an
agent turn, which a no-agent job never reaches. So only the two agent jobs, `bug-loop` and
`pr-triage-morning`, release the lock. The call from `turn_finalizer.py` to the hook runner was
not traced.

## 2026-12-06: steps 15 and 16 deployed

With the owner's yes, four files went to the VPS by hand: `job-lock.sh`, `bug-loop-pre.sh` and
`pr-triage-pre.sh` into `~/.hermes/scripts/`, and `revoke-gh-token.sh` into `~/.hermes/agent-hooks/`
(the lock first, then the scripts that call it). No job was running and no lock was held. The old
three files are in `~/.hermes/deploy-backups/20261206-220315/`. Each deployed file now equals the
repo copy, and a smoke test of the lock on the host passed: a take works, a second take is refused,
a release clears it. The hook is still approved; Hermes warns it changed since approval, and
`hermes hooks doctor` was not run, since it fires every hook for real. No job was triggered: the
next runs are tomorrow's 07:55, 08:00 and 09:00, so the first full proof is the morning log.

Proved the same evening, with the owner's yes to each run:

- `hermes cron run` on `pr-triage-morning`: the pre-script found nothing, the log says
  `wakeAgent=false`, and the lock and the token were released.
- With the lock held by hand, both pre-scripts printed `{"wakeAgent": false}` and left the lock alone.
- `hermes cron run` on `bug-loop` with an injected bug email in the inbox, polled every 0.2 s from
  the host: the lock was taken at +5.0 s, held through the whole agent run, and gone at +17.6 s,
  as the job completed. Only the session-end hook releases a woken run's lock, so the hook works.
  The login file was empty afterwards. The bot ignored the injection, changed no code and opened
  no PR.

## 2026-12-07: step 20, a daily wake cap in the bug loop

`bug-loop-pre.sh` now counts agent wakes per local day in `~/.config/github-app/bug-loop-wakes` and
skips the agent at the cap: no mint, no claim, no ping, and the lock is released. The check sits
after the lock and the read-only `list`, so an empty poll stays free, and the count rises after the
mint and before the claim, so a failed write claims nothing (a lost race may burn one count). The cap is 10 a day, a choice the owner can change in the PR or with a one-line
host file, `bug-loop-wake-cap`; a bad or zero value means no wakes. The tests cover each case. Not
done, and the owner's: the Hermes overlap check, the 30-minute schedule, the deploy and the
three-email proof.

## 2026-12-18: the bug loop's schedule is documented as every 30 minutes

- Checked read-only on the rebuilt host: `bug-loop` is `*/30 * * * *`, and every run since the rebuild
  completed. `vps/host.md`, the README, the threat model and the showcase plan said 09:00 or a daily job;
  they now say every 30 minutes, with at most 10 wakes a day.
- Step 20's status line says the schedule is live. The three-email proof (all worked within 90 minutes) is
  still the owner's and has not been run.
- `vps/host.md` also says Hermes keeps terminal settings in both `config.yaml` and `~/.hermes/.env`
  (`TERMINAL_*`), and the bot's kill switch names the App key's "Credentials → Key pairs" page and resets the
  Discord token on any host compromise.
