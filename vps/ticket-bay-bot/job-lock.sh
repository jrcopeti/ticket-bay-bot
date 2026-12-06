#!/usr/bin/env bash
# Host only: one lock so only one cron job holds the shared gh login (hosts.yml) at a time.
# `job-lock.sh take <job>` exits 0 when it took the lock, 1 when another job holds it fresh.
# `job-lock.sh release` removes it. A lock older than an hour is stale and taken over.
# The lock is a directory (mkdir is atomic, and macOS has no flock) holding "<job> <epoch seconds>".
set -u
lock=$HOME/.config/github-app/job-lock
# Stale: over an hour old by the info timestamp, or by the directory's mtime when info is unreadable.
stale() {
  local ts
  ts=$(awk '{print $2}' "$1/info" 2>/dev/null)
  [[ $ts =~ ^[0-9]+$ ]] || ts=$(stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null) || return 1
  [ $(($(date +%s) - ts)) -gt 3600 ]
}
case "${1:-}" in
  take)
    job=${2:?job name}
    for _ in 1 2; do
      if mkdir "$lock" 2>/dev/null; then
        printf '%s %s\n' "$job" "$(date +%s)" > "$lock/info"
        exit 0
      fi
      stale "$lock" || exit 1
      # Move it aside (atomic: one process wins), then check what we moved really was stale; if a
      # rival had already replaced it, put the fresh lock back. A slip here needs three jobs to start within
      # milliseconds on a stale lock; the jobs run on separate schedules, so that risk is accepted.
      mv "$lock" "$lock.old.$$" 2>/dev/null || continue
      if stale "$lock.old.$$"; then rm -rf "$lock.old.$$"; else
        # Put it back only if nobody took the lock meanwhile (never mv onto an existing directory).
        if mkdir "$lock" 2>/dev/null; then cp "$lock.old.$$/info" "$lock/info" 2>/dev/null; fi
        rm -rf "$lock.old.$$"; exit 1
      fi
    done
    exit 1 ;;
  release) rm -rf "$lock" ;;
  *) echo "usage: job-lock.sh take <job> | release" >&2; exit 2 ;;
esac
