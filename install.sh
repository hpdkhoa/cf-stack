#!/usr/bin/env bash
####################################################################
# cf-stack master installer
#
# Installs cf, cft, cfb, cfd, cfr into /usr/local/bin (or $PREFIX/bin).
# Idempotent — safe to re-run.
#
# Usage:
#   sudo ./install.sh                    install everything
#   PREFIX=$HOME/.local ./install.sh     install into a user-local prefix
#   ./install.sh --no-cf                 skip the master `cf` CLI (advanced)
#   ./install.sh --check                 dry-run; report what would happen
####################################################################
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PREFIX="${PREFIX:-/usr/local}"
BIN="$PREFIX/bin"

INSTALL_CF=1
DRY_RUN=0
for arg in "$@"; do
    case "$arg" in
        --no-cf)  INSTALL_CF=0 ;;
        --check)  DRY_RUN=1 ;;
        -h|--help)
            sed -n '2,/^####/p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "Unknown arg: $arg" >&2
            exit 2
            ;;
    esac
done

bold()  { printf "\033[1m%s\033[0m\n" "$1"; }
ok()    { printf "\033[32m✓\033[0m %s\n" "$1"; }
warn()  { printf "\033[33m!\033[0m %s\n" "$1"; }
bad()   { printf "\033[31m✗\033[0m %s\n" "$1"; }
hint()  { printf "  \033[2m%s\033[0m\n" "$1"; }
say()   { [[ $DRY_RUN -eq 1 ]] && printf "  \033[2m(would)\033[0m %s\n" "$1" || true; }

bold "cf-stack installer"
hint "prefix: $PREFIX"
hint "bin:    $BIN"
[[ $DRY_RUN -eq 1 ]] && hint "MODE: --check (dry run, no writes)"
echo

# ─── 1. Verify Python + PyYAML ───────────────────────────────────────────
if ! command -v python3 >/dev/null; then
    bad "python3 is required (3.8 or newer). Install it first."
    exit 1
fi
PYV="$(python3 -c 'import sys;print(".".join(map(str,sys.version_info[:2])))')"
ok "python3 $PYV"

if ! python3 -c "import yaml" 2>/dev/null; then
    warn "PyYAML not installed; attempting to install..."
    if [[ $DRY_RUN -eq 1 ]]; then
        say "install PyYAML via system package manager or pip"
    else
        if command -v apt-get >/dev/null; then
            sudo apt-get update -qq && sudo apt-get install -y python3-yaml
        elif command -v dnf >/dev/null; then
            sudo dnf install -y python3-pyyaml
        elif command -v yum >/dev/null; then
            sudo yum install -y python3-pyyaml
        elif command -v brew >/dev/null; then
            python3 -m pip install --user pyyaml
        elif command -v pip3 >/dev/null; then
            pip3 install --user pyyaml
        else
            bad "Could not auto-install PyYAML. Install manually, then re-run."
            exit 1
        fi
    fi
fi
python3 -c "import yaml" 2>/dev/null && ok "PyYAML available"

# Decide whether sudo is needed (writing to /usr/* or /opt/*)
SUDO=""
case "$BIN" in
    /usr/*|/opt/*)
        if [[ "$EUID" -ne 0 ]]; then SUDO="sudo"; fi
        ;;
esac

mkdir_dest() {
    if [[ ! -d "$BIN" ]]; then
        say "mkdir -p $BIN"
        [[ $DRY_RUN -eq 1 ]] || $SUDO mkdir -p "$BIN"
    fi
}

install_bin() {
    # install_bin <src> <dest-name>
    local src="$1" name="$2" dest="$BIN/$2"
    if [[ ! -f "$src" ]]; then
        bad "missing source: $src"
        return 1
    fi
    say "install -m 0755 $src $dest"
    if [[ $DRY_RUN -eq 0 ]]; then
        $SUDO install -m 0755 "$src" "$dest"
    fi
    ok "installed $name → $dest"
}

mkdir_dest

# ─── 2. Install the three primitives ────────────────────────────────────
echo
bold "Installing the three tools"
install_bin "$HERE/tools/cf-tunnel/cft"   "cft"
install_bin "$HERE/tools/cf-bridge/cfb"   "cfb"
install_bin "$HERE/tools/cf-discover/cfd" "cfd"
install_bin "$HERE/tools/cf-remote/cfr"   "cfr"

# ─── 3. Install the master cf CLI ───────────────────────────────────────
if [[ $INSTALL_CF -eq 1 ]]; then
    echo
    bold "Installing the master cf CLI"
    install_bin "$HERE/bin/cf" "cf"
else
    warn "Skipping master cf CLI (--no-cf)"
fi

# ─── 4. Final report ────────────────────────────────────────────────────
echo
bold "Installed."
echo
echo "Next steps:"
echo "  1. cf setup       # first-time setup (cft init + workspace dirs)"
echo "  2. cf adopt       # bring a source repo under management"
echo "  3. cf             # interactive menu for any task"
echo
echo "Power-user (when you want the underlying tools directly):"
echo "  cft list / add / remove / sync ..."
echo "  cfb plan / apply / status ..."
echo "  cfd scan / emit ..."
echo
[[ $DRY_RUN -eq 1 ]] && warn "This was a dry-run. Re-run without --check to install for real."
exit 0
