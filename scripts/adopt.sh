#!/usr/bin/env bash
####################################################################
# adopt.sh — convenience wrapper for `cf adopt`
#
# Bring a source-code directory under cf-stack management. Walks the
# full pipeline: cfd scan → emit infra/.env → review in $EDITOR → cfb
# plan → cfb apply.
#
# Usage:
#   ./adopt.sh                       interactive picker
#   ./adopt.sh ~/code/my-new-app     adopt the given source tree
####################################################################
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"

# Prefer cf on PATH, fall back to the sibling in the stack.
if command -v cf >/dev/null; then
    CF=cf
else
    CF="$HERE/../bin/cf"
    if [[ ! -x "$CF" ]]; then
        echo "✗ cf not found. Run ../install.sh first." >&2
        exit 1
    fi
fi

exec "$CF" adopt "$@"
