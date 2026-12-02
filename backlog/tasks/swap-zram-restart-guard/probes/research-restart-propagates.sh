#!/bin/bash
# Probe: does restarting systemd-zram-setup@zram0 propagate to dev-zram0.swap?
# Expectation (exit 0): dev-zram0.swap Requires= AND After= the setup unit
# (systemd.unit(5): Requires= restarts the dependent unit when the required one
# is explicitly restarted; After= orders the swap stop — the swapoff — first).
# Read-only, no sudo. Needs zram-generator installed and its units generated.
set -u
u=systemd-zram-setup@zram0.service
req=$(systemctl show dev-zram0.swap -p Requires --value)
aft=$(systemctl show dev-zram0.swap -p After --value)
echo "dev-zram0.swap ActiveState: $(systemctl show dev-zram0.swap -p ActiveState --value)"
echo "Requires has $u: $([[ " $req " == *" $u "* ]] && echo yes || echo no)"
echo "After has $u:    $([[ " $aft " == *" $u "* ]] && echo yes || echo no)"
echo "zram0 used (KiB): $(awk '$1=="/dev/zram0"{print $4}' /proc/swaps)"
[[ " $req " == *" $u "* && " $aft " == *" $u "* ]]
