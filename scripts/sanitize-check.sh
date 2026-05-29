#!/usr/bin/env bash
#
# Sanitization gate for the PUBLIC AvatarDirector docs site.
#
# The AvatarDirector plugin's C++ is proprietary and is sold as compiled
# binaries. This repo is public. Nothing that leaks a secret, an internal
# codename, a private repo, a local path, a customer name, the plugin's C++
# source, or its build process may be published.
#
# Run locally:   bash scripts/sanitize-check.sh
# CI runs the same script before building (see .github/workflows/deploy.yml).
#
# Exit 0 = clean. Exit 1 = a forbidden pattern was found (printed with file:line).
#
# This script intentionally does NOT enumerate the sensitive terms in plaintext
# (that would itself leak the codenames/customer name in a public file). The
# specific needles live base64-encoded in scripts/sanitize-denylist.b64 and are
# decoded at runtime. Only generic, non-revealing structural patterns are inline.
# This script and the denylist file are excluded from their own scan.

set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DENYLIST="$HERE/sanitize-denylist.b64"

# Paths that become (or feed) the published site. scripts/ is deliberately NOT
# scanned: it holds this gate plus the (encoded) denylist.
SCAN_PATHS=(src astro.config.mjs README.md)

FAIL=0

report() {
  # $1 = label, $2 = matches
  echo "::error::Sanitization gate hit — $1"
  echo "$2"
  echo
  FAIL=1
}

# --- Generic structural patterns (reveal nothing specific) -------------------
# label::extended-regex
STRUCTURAL=(
  "C++ source filename (.cpp)::\.cpp\b"
  "UE build target file (.Build.cs)::\.Build\.cs\b"
  "UE build target file (.Target.cs)::\.Target\.cs\b"
  "engine source-tree path (Source/)::(^|[^a-zA-Z])Source/"
  "local Windows drive path::[A-Za-z]:\\\\[A-Za-z0-9_]"
  "AWS access key id::AKIA[0-9A-Z]{16}"
  "generic secret assignment::(api[_-]?key|secret|token|password)[\"' ]*[:=][\"' ]*[A-Za-z0-9_\-]{16,}"
)

for entry in "${STRUCTURAL[@]}"; do
  label="${entry%%::*}"
  rx="${entry##*::}"
  hits=$(grep -RInE "$rx" "${SCAN_PATHS[@]}" 2>/dev/null || true)
  [ -n "$hits" ] && report "$label" "$hits"
done

# --- Specific needles (decoded from the base64 denylist; fixed-string, case-insensitive) ---
if [ -f "$DENYLIST" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in ""|\#*) continue ;; esac
    needle=$(printf '%s' "$line" | base64 -d 2>/dev/null) || continue
    [ -z "$needle" ] && continue
    hits=$(grep -RInIF -i -- "$needle" "${SCAN_PATHS[@]}" 2>/dev/null || true)
    [ -n "$hits" ] && report "forbidden term (denylisted)" "$hits"
  done < "$DENYLIST"
else
  echo "::warning::denylist file missing ($DENYLIST) — specific-term checks skipped."
fi

if [ "$FAIL" -ne 0 ]; then
  echo "Sanitization gate FAILED. The above must not appear in the public docs site."
  echo "If a match is a false positive, tighten the pattern in scripts/sanitize-check.sh."
  exit 1
fi

echo "Sanitization gate passed — no source-internal, secret, or private references found."
exit 0
