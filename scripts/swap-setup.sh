#!/bin/bash
# Swap: zram (zram-generator, ram / 2) as the fast first tier, plus an 8G
# swapfile in a /var/swap btrfs subvolume at lower priority as the slow tier.
#
# Called by install.sh when the Swap category is accepted. Safe to run directly.
#
# Why a script and not install_* functions: this converges system state
# (/etc/fstab, packages, live swap devices), and it must stay runnable on its
# own — a snapper rollback reverts /etc/fstab and /etc/systemd/, and re-running
# this script is the recovery. Every step checks before it acts, so a re-run on
# a converged machine changes nothing.
#
# Invariant: EVERY mutating command goes through try_sudo. The test harness
# stubs `sudo`, and that is the only thing keeping `make test` off the real
# machine. Reads (/proc/swaps, /proc/meminfo, findmnt, stat) run unprivileged;
# swapon and btrfs live in /usr/sbin, which is on sudo's secure_path but not
# necessarily the user's PATH, so they are only ever called via sudo.

set -uo pipefail

FAILED=()
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# ============================================================================
# Applicability
#
# Bails rather than failing: install.sh runs this best-effort, and a WSL or
# non-systemd machine reaching here is a normal outcome, not an error.
# ============================================================================

if grep -qi microsoft /proc/version 2> /dev/null; then
    echo "  - WSL detected; swap is managed by the host. Skipping."
    exit 0
fi

if ! command -v systemctl &> /dev/null; then
    echo "  - no systemd; skipping."
    exit 0
fi

# ============================================================================
# Helpers
#
# Duplicated from install.sh / kde-setup.sh rather than sourced: separate
# entrypoints, no shared code.
# ============================================================================

try_sudo() {
    if sudo "$@"; then
        return 0
    else
        echo "  ! sudo failed. Run manually: sudo $*"
        return 1
    fi
}

run_step() {
    local label=$1
    shift
    if "$@"; then
        echo "  + $label"
    else
        echo "  x $label"
        FAILED+=("$label")
    fi
}

# Package manager detection (Tumbleweed vs Ubuntu/Debian)
PKG=""
if command -v zypper &> /dev/null; then
    PKG="zypper"
elif command -v apt-get &> /dev/null; then
    PKG="apt"
fi

SWAP_DIR=/var/swap
SWAPFILE=/var/swap/swapfile
SWAPFILE_SIZE=8g
FSTAB_LINE="$SWAPFILE none swap defaults,pri=10 0 0"
ZRAM_SRC="$REPO/etc/systemd/zram-generator.conf"
ZRAM_DEST=/etc/systemd/zram-generator.conf

# ============================================================================
# Swapfile
#
# Runs first so that, when the old zram device is retired below, its pages
# have somewhere to land. A dedicated subvolume keeps the swapfile out of
# snapshots (btrfs refuses to snapshot a subvolume with an active swapfile).
# ============================================================================

setup_swapfile() {
    if [ "$(findmnt -no FSTYPE --target /var)" != btrfs ]; then
        echo "  - /var is not btrfs; skipping swapfile."
        return 0
    fi

    if [ ! -e "$SWAP_DIR" ]; then
        try_sudo btrfs subvolume create "$SWAP_DIR" || return 1
    elif [ "$(stat -c %i "$SWAP_DIR")" != 256 ]; then
        echo "  ! $SWAP_DIR exists but is not a btrfs subvolume; not touching it."
        return 1
    fi

    if [ ! -e "$SWAPFILE" ]; then
        try_sudo btrfs filesystem mkswapfile --size "$SWAPFILE_SIZE" "$SWAPFILE" || return 1
    fi

    if ! grep -qF "$SWAPFILE" /etc/fstab; then
        echo "$FSTAB_LINE" | try_sudo tee -a /etc/fstab > /dev/null || return 1
    fi

    if ! grep -q "^$SWAPFILE " /proc/swaps; then
        try_sudo swapon "$SWAPFILE" || return 1
    fi
}

# ============================================================================
# Retire openSUSE's systemd-zram-service
#
# It holds zram0 at 100% of RAM (unconfigurable) and conflicts with
# zram-generator. Stopping it swapoffs zram0, which pulls every page back into
# RAM — so refuse unless there is clear headroom.
# ============================================================================

# True when MemAvailable exceeds twice what zram0 holds — enough to drain
# it with a swapoff without stalling the machine.
zram0_has_headroom() {
    local used_kb avail_kb
    used_kb=$(awk '$1=="/dev/zram0"{print $4}' /proc/swaps)
    used_kb=${used_kb:-0}
    avail_kb=$(awk '$1=="MemAvailable:"{print $2}' /proc/meminfo)
    avail_kb=${avail_kb:-0}
    [ "$avail_kb" -gt $((2 * used_kb)) ]
}

retire_zram_service() {
    [ -e /usr/lib/systemd/system/zramswap.service ] || return 0

    if ! zram0_has_headroom; then
        echo "  ! not enough free RAM to drain zram0 safely; re-run when memory is free."
        return 1
    fi

    try_sudo systemctl disable --now zramswap.service || return 1
    if [ "$PKG" = zypper ]; then
        try_sudo zypper remove -y systemd-zram-service || return 1
    fi
}

# ============================================================================
# zram via zram-generator
# ============================================================================

setup_zram() {
    case "$PKG" in
        zypper)
            if ! rpm -q zram-generator > /dev/null 2>&1; then
                try_sudo zypper install -y zram-generator || return 1
            fi
            ;;
        apt)
            if ! dpkg -s systemd-zram-generator > /dev/null 2>&1; then
                try_sudo apt-get install -y systemd-zram-generator || return 1
            fi
            ;;
        *)
            echo "  ! no supported package manager; install zram-generator manually"
            return 1
            ;;
    esac

    # With a conf present, zram-generator claims zram0 at boot while a
    # still-enabled zramswap does too. Withhold the conf until it is retired.
    if systemctl is-active --quiet zramswap.service; then
        echo "  - zramswap still owns zram0; zram conf not installed — re-run once it is retired."
        return 0
    fi

    # cmp keeps re-runs sudo-free once the conf is in place.
    if ! cmp -s "$ZRAM_SRC" "$ZRAM_DEST"; then
        try_sudo install -D -m 644 "$ZRAM_SRC" "$ZRAM_DEST" || return 1
        try_sudo systemctl daemon-reload || return 1
        if ! grep -q '^/dev/zram0 ' /proc/swaps; then
            try_sudo systemctl start systemd-zram-setup@zram0.service || return 1
            return 0
        fi
        # Restarting the setup unit stops dev-zram0.swap (Requires=), which
        # swapoffs zram0 — same risk retire_zram_service guards against.
        if ! zram0_has_headroom; then
            echo "  - zram conf updated; not enough free RAM to restart zram0 — takes effect on next boot."
            return 0
        fi
        try_sudo systemctl restart systemd-zram-setup@zram0.service || return 1
        return 0
    fi

    if ! grep -q '^/dev/zram0 ' /proc/swaps; then
        try_sudo systemctl start systemd-zram-setup@zram0.service || return 1
    fi
}

# ============================================================================
# Main
# ============================================================================

echo "Configuring swap..."

run_step "swapfile" setup_swapfile
run_step "retire zramswap" retire_zram_service
# Runs even if the retirement failed: setup_zram withholds the conf while
# zramswap still owns zram0, and gates the restart (which swapoffs zram0 via
# dev-zram0.swap's Requires=) on the same headroom check — a skipped restart
# takes effect on next boot.
run_step "zram" setup_zram

# ============================================================================
# Summary
# ============================================================================

echo
if [ ${#FAILED[@]} -eq 0 ]; then
    echo "Swap configured."
    exit 0
else
    echo "Swap configured with errors:"
    for f in "${FAILED[@]}"; do
        echo "  - $f"
    done
    exit 1
fi
