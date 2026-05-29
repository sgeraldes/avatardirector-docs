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
# NOTE: this script is intentionally excluded from its own scan — it necessarily
# contains the very patterns it forbids.

set -u

# Paths that become (or feed) the published site. scripts/ is deliberately NOT
# scanned: it holds this gate's own pattern definitions.
SCAN_PATHS=(src astro.config.mjs README.md)

# Each entry: "Human label::extended-regex"
# Patterns are extended POSIX regex (grep -E). Backslashes are doubled for the
# shell. Keep these SPECIFIC — broad patterns (e.g. any U-prefixed word) would
# false-positive on legitimate prose and observable log lines.
PATTERNS=(
  "internal project codename (<ProjectName>)::<ProjectName>"
  "internal working-repo name (<ProjectName>)::<ProjectName>"
  "customer name (the integrator)::the integrator"
  "C++ source filename (.cpp)::\.cpp\b"
  "UE build target file (.Build.cs)::\.Build\.cs\b"
  "UE build target file (.Target.cs)::\.Target\.cs\b"
  "shipping-log build flag::shipping-logging-flag"
  "unique-build-env build flag::unique-build-env"
  "engine source-tree path (Source/)::(^|[^a-zA-Z])Source/"
  "internal build tool (build_manager)::build_manager"
  "internal launcher tool (launcher.py)::launcher\.py"
  "internal sync tool (sync_to_)::sync_to_"
  "plugin C++ class name::\b(the AvatarDirector component|the network manager|FTCPListenerWorker|FMicroExpressionEngine|AAvatarDirectorActor|the debug-overlay node|FPluginReflectionBridge|UProceduralAudioCaptureComponent|FAnimNode_ApplyMECurves|UAvatarHeadPostProcessAnimInstance|UAvatarBodyIdleAnimInstance)\b"
  "local Windows drive path::[A-Za-z]:\\\\(Users|Epic|<ProjectName>|RMHLipSync|avatardirector|Code|repos)"
  "private repo reference::github\.com/sgeraldes/(<ProjectName>|AvatarDirectorDemo)"
  "AWS access key id::AKIA[0-9A-Z]{16}"
  "generic API-key assignment::(api[_-]?key|secret|token|password)[\"' ]*[:=][\"' ]*[A-Za-z0-9_\-]{16,}"
)

FAIL=0
for entry in "${PATTERNS[@]}"; do
  label="${entry%%::*}"
  rx="${entry##*::}"
  # -I skip binary, -n line numbers, -E extended, -r recursive
  hits=$(grep -RInE "$rx" "${SCAN_PATHS[@]}" 2>/dev/null || true)
  if [ -n "$hits" ]; then
    echo "::error::Sanitization gate hit — $label"
    echo "$hits"
    echo
    FAIL=1
  fi
done

if [ "$FAIL" -ne 0 ]; then
  echo "Sanitization gate FAILED. The above must not appear in the public docs site."
  echo "If a match is a false positive, tighten the pattern in scripts/sanitize-check.sh."
  exit 1
fi

echo "Sanitization gate passed — no source-internal, secret, or private references found."
exit 0
