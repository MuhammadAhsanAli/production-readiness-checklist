#!/usr/bin/env bash
# Look for common secret patterns in files tracked by Git, and optionally in a built frontend bundle.
# Read-only. Usage: ./scripts/check-secrets.sh [build-dir]   (e.g. dist, build, .next/static)
set -u
PATTERNS='sk_live_[0-9A-Za-z]{10,}|rk_live_[0-9A-Za-z]{10,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|service_role|SUPABASE_SERVICE_ROLE|sk-[A-Za-z0-9_-]{20,}|xox[bap]-[0-9A-Za-z-]{10,}|ghp_[0-9A-Za-z]{36}'
found=0

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "== Tracked .env files (should not be in Git) =="
  if git ls-files | grep -E '(^|/)\.env(\.|$)' | grep -vE '\.example$|\.sample$'; then found=1; else echo "none"; fi
  echo
  echo "== Secret patterns in tracked files =="
  hits=$(git ls-files -z | xargs -0 grep -HnIE "$PATTERNS" 2>/dev/null | cut -c1-200)
  if [ -n "$hits" ]; then echo "$hits"; found=1; else echo "none"; fi
else
  echo "Not a Git repo: skipping tracked-file checks."
fi

if [ "${1:-}" != "" ]; then
  echo
  echo "== Secret patterns in build output: $1 (anything here is public) =="
  hits=$(grep -rnIE "$PATTERNS" "$1" 2>/dev/null | cut -c1-200)
  if [ -n "$hits" ]; then echo "$hits"; found=1; else echo "none"; fi
fi

echo
if [ $found -eq 1 ]; then
  echo "Possible secrets found. Move them to server-side env vars and ROTATE them: removing a key from the code doesn't make an exposed key safe."
  exit 1
fi
echo "No common secret patterns found. (This catches the obvious cases, not every secret.)"
