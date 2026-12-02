#!/bin/bash
# Probe: does the installed zram-generator create zram0 with no /etc conf?
# Expectation (exit 0): the package ships no zram-generator.conf (or .conf.d)
# in any search dir besides /etc, so with the /etc conf withheld the generator
# emits no units and cannot race zramswap.service for /dev/zram0 at boot.
# Read-only, no sudo.
set -u
found=0
for d in /run/systemd /usr/local/lib/systemd /usr/lib/systemd; do
    for p in "$d/zram-generator.conf" "$d/zram-generator.conf.d"; do
        [ -e "$p" ] && { echo "default conf: $p"; found=1; }
    done
done
rpm -ql zram-generator 2> /dev/null | grep -E '/systemd/zram-generator\.conf(\.d)?$' && found=1
echo "packaged/default zram-generator conf present: $([ $found = 1 ] && echo yes || echo no)"
[ $found = 0 ]
