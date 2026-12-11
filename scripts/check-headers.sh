#!/usr/bin/env bash
# Check HTTPS and basic security headers on a live URL. Read-only.
# Usage: ./scripts/check-headers.sh https://your-app.com
set -u
URL="${1:?Usage: $0 https://your-app.com}"
HOST="${URL#*://}"; HOST="${HOST%%/*}"

echo "== HTTP -> HTTPS redirect =="
code=$(curl -s -o /dev/null -w '%{http_code} %{redirect_url}' "http://$HOST/")
echo "http://$HOST/ -> $code"

headers=$(curl -sIL "$URL" | tr -d '\r')
check() {
  if echo "$headers" | grep -qi "^$1:"; then echo "OK      $1"; else echo "MISSING $1  ($2)"; fi
}
echo
echo "== Security headers on $URL =="
check "strict-transport-security" "forces HTTPS on return visits"
check "content-security-policy" "limits where scripts can load from"
check "x-content-type-options" "set to nosniff"
if echo "$headers" | grep -qiE '^x-frame-options:|frame-ancestors'; then echo "OK      framing protection"; else echo "MISSING framing protection  (X-Frame-Options or CSP frame-ancestors)"; fi
check "referrer-policy" "controls what URLs leak to other sites"
