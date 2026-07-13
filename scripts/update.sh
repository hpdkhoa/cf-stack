#!/usr/bin/env bash
####################################################################
# update.sh — re-run the master installer to pull in new versions
####################################################################
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
exec "$HERE/../install.sh" "$@"
