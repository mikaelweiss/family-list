#!/bin/bash
# PostToolUse hook: auto-format files edited by Edit/Write.
# Always exits 0, formatting problems must never block the edit.

file_path=$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input", {}).get("file_path", ""))' 2>/dev/null)

if [ -z "$file_path" ] || [ ! -f "$file_path" ]; then
    exit 0
fi

case "$file_path" in
    *.swift)
        if command -v swiftformat >/dev/null 2>&1; then
            swiftformat "$file_path" --quiet
        fi
        ;;
esac

exit 0
