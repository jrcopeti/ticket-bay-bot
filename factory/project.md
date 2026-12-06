# Project profile

This is ticket-bay-bot's profile. The agents read it next to `AGENTS.md`; the rules here bind them
like the core's.

## Project

A showcase repo: shell scripts, host config and public docs for ticket-bay-bot, a Hermes agent on a
VPS that runs a bug loop and PR triage on the ticket-bay fork. It has no app and no UI. It shares
the host with Telma (jrcopeti/telma) and nothing else.

## Reject rules

Intake rejects requests that would make the bot write to this repo (its GitHub App is installed on
the ticket-bay fork only), that resume, trigger (`hermes cron run`) or switch on any agent job
without the owner's approval, or that add secrets or personal data.

## Security

This project's hot spots:

- The bot must never gain write access to this repo. Its GitHub App is installed on the ticket-bay
  fork only.
- Check `vps/` for changes to egress (the squid allowlist), token minting and revoking, the network
  guard, shell quoting of untrusted issue, email and PR text, and skills or memory that load into
  the agent.
- Check that no key, webhook URL, inbox address, Discord ID, IP address or private repo name enters
  the repo, docs or examples (see `.gitleaks.toml`), and that `.githooks/` and the CI secret scan
  are not weakened.

## UX

This project has no app. Its users are the owner and readers of the public docs (README,
`docs/showcase/`). For a docs or script change, check that the instructions work as written,
commands are copy-pasteable, and links resolve.

## UI

This project has no app, no theme and no design tokens. Its only rendered output is Markdown docs
and `factory/dashboard.html`. If the branch has no visual change, say so and pass.

## Approver escalations

Escalate also when the change:

- changes deploy or hosting config, CI, anything under `.github/`, `.githooks/` or `vps/`,
  `.gitleaks.toml`, or the bot's egress, token or network guard scripts;
- adds or edits public prose (README, threat model, ADRs, `docs/showcase/`): the owner approves each
  doc in its PR;
- could expose a key, webhook URL, inbox address, Discord ID, IP address or private repo name;
- resumes, triggers or switches on an agent job on the VPS.
