#!/usr/bin/env bash
# Host only: one lock so only one cron job holds the shared gh login (hosts.yml) at a time.
# `job-lock.sh take <job>` exits 0 when it took the lock, 1 when another job holds it fresh.
# `job-lock.sh release` removes it. A lock older than an hour is stale and taken over.
# The lock is a directory (mkdir is atomic, and macOS has no flock) holding "<job> <epoch seconds>".
set -u
lock=$HOME/.config/github-app/job-lock
case "${1:-}" in
  take)
    job=${2:?job name}
    for _ in 1 2; do
      if mkdir "$lock" 2>/dev/null; then
        printf '%s %s\n' "$job" "$(date +%s)" > "$lock/info"
        exit 0
      fi
      # A lock whose info isn't written yet counts as fresh.
      ts=$(awk '{print $2}' "$lock/info" 2>/dev/null)
      [[ $ts =~ ^[0-9]+$ ]] || exit 1
      [ $(($(date +%s) - ts)) -gt 3600 ] || exit 1
      rm -rf "$lock"
    done
    exit 1 ;;
  release) rm -rf "$lock" ;;
  *) echo "usage: job-lock.sh take <job> | release" >&2; exit 2 ;;
esac
