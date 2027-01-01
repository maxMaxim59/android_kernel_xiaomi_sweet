#!/usr/bin/env bash
set -euo pipefail

# Root profiles are deliberately mutually exclusive. FinaSU owns the
# CONFIG_KSU interface; KSU-Universal is an alternative LKM, not an additional
# in-tree driver.
SRC=$(cd "$(dirname "$0")/.." && pwd)
CACHE=${FINASU_DIR:-$SRC/.cache/FinaSU}
REF=${FINASU_REF:-dev}
cd "$SRC"

usage() {
	cat <<'EOF'
Usage:
  ./sweet/root.sh finasu [ref]  fetch FinaSU and integrate its kernel driver
  ./sweet/root.sh cleanup       remove the FinaSU integration

The default ref is the FinaSU development branch. Pin FINASU_REF to a tag or
commit for reproducible releases.
EOF
}

case "${1:-}" in
finasu)
	REF=${2:-$REF}
	if [ ! -d "$CACHE/.git" ]; then
		mkdir -p "$(dirname "$CACHE")"
		git clone https://github.com/LyraVoid/FinaSU.git "$CACHE"
	fi
	git -C "$CACHE" fetch --tags --force origin
	git -C "$CACHE" checkout --detach "$REF"
	"$CACHE/kernel/setup.sh" --dir "$CACHE"
	;;
cleanup)
	if [ -x "$CACHE/kernel/setup.sh" ]; then
		"$CACHE/kernel/setup.sh" --cleanup
	fi
	;;
*)
	usage
	exit 2
	;;
esac
