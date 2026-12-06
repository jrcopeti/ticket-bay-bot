#!/usr/bin/env bash
# The repo's checks. Exit 0 only when the branch is fit to review.
#
# The gate runs this script from the main checkout with the job's worktree as
# the working directory. Keep it fast, deterministic and non-interactive: no
# watch modes, no prompts, nothing that rewrites files.
#
# Mirrors .github/workflows/tests.yml and the hooks job in secret-scan.yml.
# Left out: vps/ticket-bay-bot/egress/test-egress.sh (needs Docker; CI runs it)
# and the gitleaks full-history scan (CI runs it). The publish-pr-review test
# needs flock, which macOS lacks, so it runs only where flock exists.
set -euo pipefail

for t in \
  vps/skills-sync/test-skills-update.sh \
  vps/ticket-bay-bot/test-memory-diff.sh \
  vps/ticket-bay-bot/test-pull-repos.sh \
  vps/ticket-bay-bot/test-revoke-gh-token.sh \
  vps/ticket-bay-bot/test-squid-denials.sh \
  demo-bugs/test-plant.sh \
  .githooks/test-hooks.sh
do
  echo "== $t"
  bash "$t"
done

if command -v flock >/dev/null 2>&1; then
  echo "== vps/ticket-bay-bot/tools/test-publish-pr-review.sh"
  bash vps/ticket-bay-bot/tools/test-publish-pr-review.sh
else
  echo "skip vps/ticket-bay-bot/tools/test-publish-pr-review.sh (no flock; CI runs it)" >&2
fi
