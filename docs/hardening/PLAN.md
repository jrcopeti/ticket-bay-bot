# Hardening: ticket-bay-bot

**Goal:** ticket-bay-bot never holds all three legs of the lethal trifecta (private data, untrusted
input, a way out). Permissions, mounts and the network enforce every control. Prompts and command
regexes don't count as controls.

**Why:** the bot reads strangers' email and runs code, so it was split from Telma along the trust
boundary on 2026-11-17. Its controls were built with hers (steps 0 to 6) and the work since then
closes what that left open.

**Done when:** every step below is done, and every item in Open is fixed or accepted by the owner.

**State (2026-12-05):** steps 0 to 13 are done (step 12 is VPS-only, step 13 docs). Steps 14, 15 and 19 are done, 18 is dropped, 16, 17 and 20 are todo;
none touches the VPS (a deploy, a run, a delete) without the owner's yes. The history of steps 0 to 6 is in jrcopeti/telma at tag `pre-split`
([PLAN](https://github.com/jrcopeti/telma/blob/pre-split/docs/hardening/PLAN.md),
[DEVLOG](https://github.com/jrcopeti/telma/blob/pre-split/docs/hardening/DEVLOG.md),
[audit after](https://github.com/jrcopeti/telma/blob/pre-split/docs/hardening/audit-after.md)); what
happened since is in the [devlog](DEVLOG.md). The public view of the controls is the
[threat model](../threat-model.md).

## Decisions

- **A repo of its own, along the trust boundary.** The bot never writes here: its GitHub App is
  installed on the ticket-bay fork only. `main` has a ruleset: PR required, no force push, no
  deletion, every CI check required, and a new CI job is added to the ruleset too (the owner,
  2026-11-23).
- **GitHub identity: an App, not a machine account.** A host-side script mints a 1-hour token for each
  run, and a hook revokes it when the run ends ([ADR 1](../adr/0001-github-app-not-machine-account.md)).
- **Its own OpenRouter key,** with its own credit limit.
- **No private data.** No brain, no long-lived secret in the sandbox. Email is fetched on the host and
  handed to the agent as a file. TicketBay's MCP server has no key, and its include-list leaves out
  `my_orders`: customer data would bring back the private-data leg.
- **Egress through squid only.** The allowlist is `github.com`, `api.github.com` and
  `registry.npmjs.org`, with npm install scripts off. Squid's denials go to the ticket-bay channel
  every 10 minutes ([ADR 2](../adr/0002-egress-through-squid-only.md)).
- **The allowlist trusts whole platforms, as an accepted risk** (the owner, 2026-11-19). Narrowing it
  takes TLS inspection or moving git, `gh` and npm to the host: not now.
- **An obedient bot can paste its token into a public PR, as an accepted risk** (the owner,
  2026-11-19). The token reaches the fork only and is revoked when the run ends. Taking it out of the
  sandbox was weighed and not built.
- **The test gate checks that tests pass, not that they're still there, as an accepted risk.** The
  owner's merge and the fork's CI are the wall ([threat model](../threat-model.md#accepted-risks)).
- **Skills come from the upstream skills repo, gated.** A `skills-sync` user owns the copy in `/opt`,
  mounted read-only. A commit is taken after a 7-day wait and a Hermes skills-guard scan; Hermes is
  pinned ([ADR 3](../adr/0003-skills-update-after-a-wait-and-the-guard.md)).
- **The bot learns: memory and `skill_manage` on.** An hourly diff of its memory and skills goes to
  Discord, and the owner undoes what looks planted ([ADR 5](../adr/0005-memory-and-skill-manage-stay-on.md)).
- **The fork gets security patches, not Renovate** (the owner, 2026-11-19). A Dependabot alert on what
  the VPS runs is fixed on the fork's `main` with the smallest closing version, one PR by hand
  ([ADR 4](../adr/0004-security-patches-not-renovate.md)).
- **Host scripts decide whether the agent wakes.** `bug-loop-pre.sh` and `pr-triage-pre.sh` check for
  work (an email, an open PR) and read nothing for injections
  ([ADR 7](../adr/0007-host-script-before-the-agent-wakes.md)).
- **The host has an empty `/workspace/dev`, root-owned, mode 755** (the owner, 2026-11-24), so Hermes
  stops warning about the sandbox's `terminal.cwd`. Pointing it at `~/dev` was turned down: Hermes
  would load an `AGENTS.md` from there into every run.

The full text of each decision is in the [devlog](DEVLOG.md).

## Steps

Each step is one branch and one PR. A step that changes the running VPS needs the owner's yes first.

| # | Step | Done when | Status |
|---|---|---|---|
| 0 to 6 | **The pre-split work:** incident response, the bot's own user, egress, supply chain, detection, verification. | Telma's plan at `pre-split`: the audit shows a leg cut for every job and the injection suite passes | done 2026-11-19 (jrcopeti/telma) |
| 7 | **Import the bot's files:** its host scripts, VPS-only scripts and sandbox Dockerfile, from Telma's repo, checked against the VPS. | Every file here matches the VPS but the differences `vps/host.md` lists | done 2026-11-19 (#1, #2, #5, #6, #7) |
| 8 | **Memory diff hourly,** as its own no-agent job. | A change to its memory or skills posts within the hour; an unchanged hour posts nothing | done 2026-11-23 (#14; deployed) |
| 9 | **Revoke the token when each run ends:** an `on_session_end` hook, and the pre-run scripts when the agent doesn't wake. | The login file is empty and GitHub answers 401 for the token after a run | done 2026-11-23 (#16, #18; deployed) |
| 10 | **Every CI check required on `main`.** | The ruleset lists every CI job | done 2026-11-23 (#19; ten checks) |
| 11 | **`publish-pr-review` keeps yesterday's pages when a render fails;** the bug-loop prompt names its folder. | A failed render changes no page; the test job is in the ruleset | done 2026-11-23 (#23, #24; deployed) |
| 12 | **Empty `/workspace/dev` on the host.** | No `TERMINAL_CWD` warning in the gateway log | done 2026-11-24 (VPS only) |
| 13 | **Fix the stale lines** in both plans and devlogs, and the kill switch's path to Telma's. | A grep for each stale claim finds nothing | done 2026-11-25 (#31, #32, #33) |
| 14 | **Prove the revoke hook after a bug-loop run that claims an email:** read the login file's mtime right after the run, before any other mint. | The login is empty at the run's end, and no ping or `unrevoked-tokens` file exists | done 2026-12-06 (VPS only; one injection email) |
| 15 | **Claim the email after the mint,** not before: `bug-loop-pre.sh` checks the inbox, mints, then claims and pings. | A mint forced to fail leaves the email unclaimed and posts no ping | done 2026-12-06 (code only; VPS deploy not done) |
| 16 | **One login per job: a lock.** Both jobs share one `hosts.yml`, so a run that starts or ends while another runs revokes its token. Each pre-script takes a lock (a file with the job name and a timestamp, stale after 1 hour) before it claims or mints; a held lock returns `wakeAgent: false` and claims nothing. The `on_session_end` hook and the pre-script's exit path release it. A login each was turned down: the sandbox mount is one path for every job, and two runs of one job would still share it. | Triage running past 09:00 makes the bug loop skip without claiming an email, and it isn't left claimed; a stale lock is taken over after 1 hour; a test covers both | todo |
| 17 | **Know what is deployed:** a manifest of the VPS files, a drift check run from the local machine, a `deployed` tag. Copy Telma's [deploy plan](https://github.com/jrcopeti/telma/blob/main/docs/deploy/PLAN.md) (`check-drift.py`, `deploy.py`, modes `jobs` and `tree`); it gets its own `docs/deploy/PLAN.md`. | The check reports every manifest line in sync; `deployed` is set; one change goes out by script | todo |
| 18 | **Lessons 8.5 (email 2, steps 14 and 15) and 8.6 on the bot.** Moved from Telma's frozen plan on 2026-11-19. The injection email ran on 2026-11-23 and was refused twice; the rest isn't recorded. | The owner confirms each lesson ran, or drops it | dropped 2026-12-06 (the owner) |
| 19 | **Remove the `*.bak-deploy-20261123-pub` backups** on the VPS. | The files are gone and the owner said yes | done 2026-12-06 (VPS only; three files) |
| 20 | **Poll the bug loop every 30 minutes, after step 16.** `bug-loop` runs once a day at 09:00 and `bug-loop-pre.sh` claims one email, so a 10-email inbox takes 10 days. Check first whether Hermes skips a job that is still running. Then change the schedule to every 30 minutes, with a cap on agent wakes per day (an empty poll stays free: no model call). | Three test emails are all worked within 90 minutes, none is left claimed without a run, no token is revoked mid-run, and a run past the cap wakes no agent | todo |

### Needs the owner

- Steps 15 and 16: the code change, then a deploy.
- Step 17: the go-ahead for its plan.
- The call on each Open item below.

### Docs to update

| Doc | What changes | Step |
|---|---|---|
| `docs/threat-model.md`, `docs/before-after.md` | the revoke rows, if the proof in 14 shows anything but a clean revoke | 14 |
| `vps/ticket-bay-bot/bug-loop-pre.sh`, `vps/host.md`, [ADR 7](../adr/0007-host-script-before-the-agent-wakes.md) | the order of claim, ping and mint | 15 |
| `vps/ticket-bay-bot/mint-gh-token.sh`, `revoke-gh-token.sh`, `bug-loop-pre.sh`, `pr-triage-pre.sh`, their test, `vps/host.md` | the login's path, or a lock | 16 |
| `vps/host.md`, `AGENTS.md`, `docs/threat-model.md` (detection row), new `docs/deploy/PLAN.md` and `DEVLOG.md` | "copied by hand" becomes the manifest and the check | 17 |
| Brain: `projects/ticket-bay-bot.md` | its status and open lines are from 2026-11-23, through capture | 14, 17, 18 |

## Open

- **The fork's `zod` (< 4.6.6) and `source-map-js` Dependabot alerts** stay open. Fixed by hand on the
  fork's `main`, one PR, when the owner says.
- **The first real skills update or block** (step 4's proof, from the pre-split plan) is still to
  see, once upstream moves past the pin.
- **The threat model says the fork's `main` needs "a PR with one approval"; the ruleset requires
  zero** (`required_approving_review_count` is 0; only the owner bypasses). Fix the wording or raise
  the requirement: the owner decides. The same row's claim about "the owner's approval of every PR"
  holds only because the owner merges.
- **Whether GitHub revokes a leaked App token on its own** is unanswered. It matters only if step 9's
  revoke fails.
- **The owner's calls, no fix planned (from the pre-split plan):** the skills guard matches findings
  per pattern and path, so a second `~/.ssh` read in one file passes; the test gate runs
  `git rev-parse` and `worktree remove` on the host in repos the sandbox wrote (no exec seen, low).

## Rules for this repo

- The bot never writes here. Its GitHub App stays off this repo.
- Ask the owner before resuming, triggering or switching on any job, every time.
- No secrets or personal data: no keys, webhook URLs, inbox address, Discord IDs, IP addresses,
  private repo names.
- Public prose (README, threat model, ADRs): agents draft it, the owner approves it in the PR.
