# Showcase: the public docs

**Goal:** a reader who lands on `jrcopeti/ticket-bay-bot` understands what the bot does, what
threatens it and why each control exists, without reading the devlogs. The fork `jrcopeti/ticket-bay`
is the other half: the bot's real PRs live there, and they're the proof it works. At least eight of
them fix bugs planted in the fork and reported by email: three merged, five open.

**Why:** Telma's [showcase plan](https://github.com/jrcopeti/telma/blob/main/docs/showcase/PLAN.md)
gave this repo the bug-loop demo and the bot's before/after rows (the owner, 2026-11-19 and
2026-11-20). The repo started with no README, threat model or ADRs, and the fork's README didn't say
the bot works there.

**Done when:** the steps below are done, the fork holds at least eight bot PRs that fix planted bugs
(three merged, five open), and every item in Open is decided or done.

**State (2026-12-05):** steps 1 to 5 are done. The bugs are planted (6a, 6b), but the bot has no open
PR on the fork: its one fix, #26, was closed unmerged on 2026-11-28. The fork's README section is
merged with `pull/TBD` links, and this repo's README is a draft with placeholders. What is left runs
in order: 6c, 6d, 7b, 8. TicketBay and the bot's skills started from open-source repos, credited once
in the README; they're the owner's product now, and the docs treat them that way. The history is in
the [devlog](DEVLOG.md).

## Decisions

- **Agents draft the docs; the owner approves each one in its PR** (the owner, 2026-11-19).
- **One doc per branch and PR,** in this order: personal-data net, threat model, before/after table,
  ADRs, the bot's live files, demo bugs, the fork's README section, this repo's README last, so each
  README links docs and PRs that exist.
- **Before each PR, an agent reads the whole diff** for personal data the scan can't catch (names,
  private repo names, home paths, anything from an email), on top of gitleaks. Screenshots and GIFs
  too.
- **Changes to the fork are the owner's PRs,** never the bot's: the demo-bug plants and the README
  section.
- **Every bug-loop run is started by the owner,** or by the scheduled job the owner switched on. Agents
  ask first.
- **Eight bugs, planted on the fork's `main`** (the owner, 2026-11-22; [ADR 6](../adr/0006-demo-bugs-planted-on-main.md)).
  `main` is the bug loop's only base: no switching for a demo, and security patches leave no demo
  branch to rebase. The owner merges three fixes and leaves five open, so those bugs stay planted.
- **The pack lives in this repo,** in `demo-bugs/`: on the fork, the bot's checkout would hold the
  answers ([demo-bugs/README.md](../../demo-bugs/README.md)).
- **The README links only the demo-bug PRs.** The older fork PRs (#11 to #13, #16) are closed.
- **The README's numbers:** bug-loop runs, PRs the bot opened on the fork and how many were merged,
  PR-triage verdicts (✅/🤔/⚠️), cost per run (OpenRouter), and test-gate verdicts
  (`verify-tests.log`) (the owner, 2026-11-22).
- **The README is prose a non-technical reader can follow,** per the brain's prose-docs guideline.

## Steps

| # | Doc | Done when | Status |
|---|---|---|---|
| 1 | **Personal-data net:** home paths, a local list of private values, EXIF stripping, in the hooks and in CI. | The hooks block each class in a test; CI scans the full history | done 2026-11-22 (#10, #12) |
| 2 | **Threat model:** `docs/threat-model.md`, the trifecta per job, the control for each leg, the accepted risks. | The owner approves it in its PR | done 2026-11-22 (#11) |
| 3 | **Before/after table:** `docs/before-after.md`, the bot-only rows and the overlaps with Telma's. | The owner approves it in its PR | done 2026-11-23 (#13) |
| 4 | **ADRs:** `docs/adr/`, seven, one per decision the owner picked. | The owner approves them in their PR | done 2026-11-23 (#15) |
| 5 | **The bot's live files,** only what the owner wrote: `SOUL.md`, `config.overrides.yaml`, the cron prompts, the skills pin in `vps/host.md`. | Every file in `vps/` matches the VPS but the differences `host.md` lists | done 2026-11-23 (#22, trimmed in #27) |
| 6a | **The demo-bug pack:** eight folders with a patch and an email, `plant.sh`, `test-plant.sh` in CI. | `plant.sh` applies all eight in order on a copy of the fork | done 2026-11-23 (#28) |
| 6b | **Plant the eight bugs** on the fork's `main`, one owner PR each. | The fork's `main` carries all eight; the mutation check failed on seven, as expected | done 2026-11-23 (fork #18 to #25; #29) |
| 6c | **Send the emails and run the bug loop.** Send 01 to 08 (01 again: its PR was closed), one run each, the owner starting every run. | The fork has eight bot PRs, one per bug, each with a test and a green gate verdict in `verify-tests.log` (a read of the VPS, with the owner's yes) | todo; 01 ran 2026-11-23 (fork #26, closed 2026-11-28) |
| 6d | **The owner merges three** fixes (04, 07, 08) and leaves five open. 06 stays open: its plant deleted the race test, which the fix won't restore. Not both 01 and 02: they touch adjacent lines. | Three bot PRs merged, five open, on the fork's PR page, and no two open PRs conflict | todo |
| 7a | **The fork's README section,** written and merged. | The section is on the fork's `main` | done 2026-11-25 (fork #27) |
| 7b | **The fork's README links:** replace the eight `pull/TBD` links with the fix PRs. | No `TBD` on the fork's README | todo, after 6c |
| 8 | **This repo's README:** the bug loop, PR triage, the numbers, the fix-PR links, the live files, Telma's repo, the threat model, ADRs and kill switch. | No `TBD` or draft marker; the owner approves it in its PR | draft (#30, #34); placeholders: five screenshots and a GIF, the numbers, eight fix-PR links, the licence |

### Needs the owner

- Step 6c: send the emails, and start each bug-loop run. An agent sends the emails only on a yes, as
  on 2026-11-23.
- Step 6d: review and merge, with the ruleset bypass.
- Step 8: the screenshots, the licence and the approval.
- The call on each Open item below.

### Docs to update

| Doc | What changes | Step |
|---|---|---|
| The fork's `README.md` | the eight `pull/TBD` links | 7b |
| `README.md` | the screenshots, the numbers table, the eight links, the licence, the draft marker | 8 |
| `docs/threat-model.md`, row 3 | "one approval" against a ruleset that requires none | Open |
| `demo-bugs/README.md` | which fixes are merged, once 6d is done | 6d |
| `docs/before-after.md` | the test-gate and token rows, if a run changes what they say | 6c |
| Brain: `projects/ticket-bay-bot.md`, `notes/ticket-bay-bot-demo-bug-pack.md` | both stop at 2026-11-23, through capture | 6c |

## Open

- **Why was fork PR #26 closed?** The owner closed it on 2026-11-28, unmerged, and it was the bot's
  only fix. Decide whether 01's email is sent again as is.
- **The threat model's "one approval" (row 3) against the fork's ruleset, which requires none.** Fix
  the wording or raise the requirement: the owner decides. Lives in the
  [hardening plan](../hardening/PLAN.md#open) too.
- **The repo's licence.** The README says "TBD, the owner chooses", and the repo has no `LICENSE`.
  Telma has an MIT licence, a `SECURITY.md` and GitHub topics; this repo has a description and no
  topics.

## Screenshot shot list (the owner captures)

PNGs, or one short GIF, into `docs/assets/`. An agent checks each one for personal data before it's
committed. Blur or crop: the inbox address, the sender's address, Discord server and channel names
other than the ticket-bay ones, user names and avatars other than the bot's and the owner's, IPs,
webhook URLs and URLs of private repos.

1. **The email:** a bug report sent to the support inbox.
2. **The ping:** the bot's 🎫 message in the ticket-bay channel when it claims the email.
3. **The PR:** the PR it opened on the fork, with its test and the test gate's verdict.
4. **PR triage:** a morning triage post in Discord.
5. **An alert:** a `🚫 squid blocked` post (crop the IP).
6. **Optional GIF:** 20 to 30 seconds of 1 to 3.

## Rules for this repo

- No secrets or personal data: no keys, webhook URLs, inbox address, Discord IDs, IP addresses,
  private repo names.
- The bot never writes here, and the fork's plants are the owner's PRs.
