#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel)
missing=0
for tool in xcodegen swiftformat swiftlint xcbeautify; do
  if ! command -v "$tool" >/dev/null; then
    echo "$tool is not on PATH: brew install $tool"
    missing=1
  fi
done
[ "$missing" -eq 0 ] || exit 1

xcodegen generate --spec "$root/project.yml" --project "$root"
git -C "$root" config core.hooksPath .githooks
echo "Setup complete."
