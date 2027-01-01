#!/bin/sh
# Compatibility entry point. Use the complete serial replay.
set -eu
exec python3 -B "$(dirname "$0")/../replay.py" "$@"
