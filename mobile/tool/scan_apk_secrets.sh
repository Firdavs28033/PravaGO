#!/usr/bin/env bash
# Fails when an APK contains an AI provider key, its variable name or a
# provider host (ROADMAP Phase 6: "no provider key in the app binary"). The
# app must reach AI only through the PravaGO backend, so even a bare
# provider host means an integration that does not belong there.
set -euo pipefail

pattern='sk-ant-[A-Za-z0-9]|sk-proj-[A-Za-z0-9]|ANTHROPIC_API_KEY|OPENAI_API_KEY|GEMINI_API_KEY|api\.anthropic\.com|api\.openai\.com|generativelanguage\.googleapis\.com'

[ "$#" -gt 0 ] || { echo "usage: $0 app.apk..." >&2; exit 2; }
status=0
for apk in "$@"; do
  dir="$(mktemp -d)"
  # Entries are compressed inside the APK, so scan the unpacked files.
  unzip -qq "$apk" -d "$dir"
  if hits="$(grep -raoEl "$pattern" "$dir")"; then
    echo "::error::AI provider key or host found in $apk:"
    echo "${hits//$dir\//  }"
    status=1
  else
    echo "$apk: no AI provider keys or hosts ($(find "$dir" -type f | wc -l) files scanned)"
  fi
  rm -rf "$dir"
done
exit "$status"
