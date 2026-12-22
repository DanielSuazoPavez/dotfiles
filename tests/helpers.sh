# shellcheck shell=bash
# helpers.sh — shared scaffolding for the test suites in this directory.
# Sourced by each tests/test_*.sh; not executable, do not run it.
#
# Every suite runs install.sh/uninstall.sh against a throwaway HOME. The
# isolation is three independent mechanisms (see run_install_sh) and all three
# are load-bearing — dropping any one lets a test touch the real machine.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

FAILURES=0

# Assertions record and continue rather than exiting, so one failure doesn't
# mask the rest of the suite (same posture as install.sh's run_install).
assert_eq() {
    local actual=$1 expected=$2 label=$3
    if [ "$actual" = "$expected" ]; then
        echo "  + $label"
    else
        echo "  x $label" >&2
        echo "      expected: $expected" >&2
        echo "      actual:   $actual" >&2
        FAILURES=$((FAILURES + 1))
    fi
}

assert_contains() {
    local haystack=$1 needle=$2 label=$3
    if [[ $haystack == *"$needle"* ]]; then
        echo "  + $label"
    else
        echo "  x $label (missing substring: $needle)" >&2
        FAILURES=$((FAILURES + 1))
    fi
}

assert_not_contains() {
    local haystack=$1 needle=$2 label=$3
    if [[ $haystack != *"$needle"* ]]; then
        echo "  + $label"
    else
        echo "  x $label (unexpected substring: $needle)" >&2
        FAILURES=$((FAILURES + 1))
    fi
}

assert_absent() {
    local path=$1 label=$2
    if [ ! -e "$path" ]; then
        echo "  + $label"
    else
        echo "  x $label ($path exists)" >&2
        FAILURES=$((FAILURES + 1))
    fi
}

assert_link_absent() {
    local path=$1 label=$2
    if [ ! -L "$path" ]; then
        echo "  + $label"
    else
        echo "  x $label ($path is still a symlink)" >&2
        FAILURES=$((FAILURES + 1))
    fi
}

assert_link_present() {
    local path=$1 label=$2
    if [ -L "$path" ]; then
        echo "  + $label"
    else
        echo "  x $label ($path is not a symlink)" >&2
        FAILURES=$((FAILURES + 1))
    fi
}

finish() {
    echo
    if [ "$FAILURES" -eq 0 ]; then
        echo "PASS: ${BASH_SOURCE[1]##*/}"
        exit 0
    fi
    echo "FAIL: ${BASH_SOURCE[1]##*/} ($FAILURES assertion(s) failed)" >&2
    exit 1
}

# Create the throwaway HOME. WORK is the parent of everything this suite
# writes; SCRATCH is the fake $HOME inside it.
scratch_home() {
    WORK=$(mktemp -d) || { echo "FATAL: mktemp failed" >&2; return 1; }
    # Guard the cleanup on a non-empty WORK: an unset variable here would make
    # the trap expand to `rm -rf /`.
    if [ -z "$WORK" ]; then
        echo "FATAL: WORK is empty after mktemp" >&2
        return 1
    fi
    SCRATCH="$WORK/home"
    STUB="$WORK/stubs"
    mkdir -p "$SCRATCH" "$STUB"
    # shellcheck disable=SC2064  # expand WORK now, not at trap time
    trap "rm -rf '$WORK'" EXIT
    export WORK SCRATCH STUB
}

# Stub every tool an install_* function guards on. Each installer opens with
# `command -v <tool> && return 0`, so a stub on PATH makes it a no-op — no
# network. sudo itself is stubbed too, so a step that writes system state
# (configure_earlyoom, kde-setup's localectl) can never reach root. Deliberately does NOT stub git/find/readlink/sed/grep:
# the harness itself needs those.
stub_path() {
    local t
    for t in starship zellij nvim zoxide fzf rg broot bat trash duckdb \
             uv node npm docker claude ghostty crontab systemctl fc-list fc-cache unzip \
             earlyoom sudo; do
        printf '#!/bin/sh\nexit 0\n' > "$STUB/$t"
        chmod +x "$STUB/$t"
    done

    # fc-list must report the fonts present, not just exit 0: install_nerd_fonts
    # early-returns on a match, and a silent stub would fall through to curl.
    printf '#!/bin/sh\nprintf "%%s\\n" "JetBrainsMono Nerd Font" "FiraCode Nerd Font"\n' \
        > "$STUB/fc-list"
    chmod +x "$STUB/fc-list"

    # systemctl must report units inactive: swap-setup.sh's setup_zram returns
    # early while `is-active zramswap.service` succeeds, and a blanket exit 0
    # would skip its conf install and headroom-gated restart. is-enabled stays
    # 0 so install.sh's enable steps keep early-returning.
    # shellcheck disable=SC2016  # $1 belongs to the stub, not this shell
    printf '#!/bin/sh\n[ "$1" = is-active ] && exit 3\nexit 0\n' > "$STUB/systemctl"
    chmod +x "$STUB/systemctl"
}

# Run install.sh fully isolated. Two mechanisms, each necessary:
#   PATH stubs        - installers early-return instead of fetching/sudo-ing.
#                       This covers the GUI installers too: ghostty guards on
#                       `command -v ghostty`, and install_nerd_fonts early-returns
#                       when the fc-list stub reports both fonts present.
#   GIT_CONFIG_GLOBAL - install.sh runs `git config --global`, and because the
#                       real ~/.gitconfig is a symlink into this repo, git
#                       would otherwise write THROUGH it into the tracked file
#                       even with HOME redirected
# Answers: starship, neovim, zellij, zoxide, cli-extras, cron, earlyoom, swap,
# runtimes, claude, ghostty, fonts, kde, kdeconnect, wireplumber. One character per prompt, NO newlines between them —
# prompt_category uses `read -n 1`, so a separator newline would be consumed as
# the next prompt's answer (an empty REPLY). That reads as "yes" at a [Y/n]
# prompt, which is why a newline-separated stream appeared to work: the answers
# were landing on the wrong prompts and the y-defaults masked it. A [y/N] prompt
# takes empty as "no" and exposes the misalignment.
#
# The answer stream is EXACT-FIT and must be extended in lockstep if a prompt
# is added to install.sh. It cannot self-detect a mismatch: on EOF `read`
# returns non-zero but leaves REPLY empty, so a short stream answers each
# remaining prompt with its default instead of failing. The accepted_categories
# assertion in test_install.sh is the only guard against that.
run_install_sh() {
    env PATH="$STUB:$PATH" HOME="$SCRATCH" GIT_CONFIG_GLOBAL="$WORK/gitconfig" \
        "$REPO_ROOT/install.sh" <<< $'yyyyyyyyyyyyyyy\n' \
        > "$WORK/install.log" 2>&1
}

run_uninstall_sh() {
    printf 'y\n' | env HOME="$SCRATCH" "$REPO_ROOT/uninstall.sh" 2>&1
}

# Categories the last run actually entered, one per line, sorted.
#
# `read -p` writes its prompt only to a TTY, so with piped stdin the questions
# never reach the log — the accepted categories are the observable proxy. Pin
# this so a prompt added to install.sh shifts the answer stream and fails here,
# rather than silently defaulting to yes (on EOF `read` leaves REPLY empty and
# prompt_category treats empty as yes).
accepted_categories() {
    # LC_ALL=C so the ordering is machine-independent, not locale-dependent.
    grep -oP '^Installing \K.*(?=\.\.\.$)' "$WORK/install.log" | LC_ALL=C sort
}

# Symlinks under the scratch HOME, as $HOME-relative paths, sorted.
link_set() {
    find "$SCRATCH" -type l | sed "s|^$SCRATCH||" | sort
}

# The dests an all-yes run should produce, derived from LINKS so that adding a
# config updates the expectation automatically. Every group is prompted, so every
# LINKS entry is expected — no filtering.
expected_dests() {
    local entry dest
    for entry in "${LINKS[@]}"; do
        dest=${entry##*:}
        echo "${dest#"$HOME"}"
    done | sort
}
