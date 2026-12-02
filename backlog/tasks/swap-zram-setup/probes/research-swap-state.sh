#!/bin/bash
# Probe: does the hand-built swap setup the task notes describe still hold?
# Expectation (exit 0): /var/swap/swapfile is an active swap AND has an fstab line.
# Also prints the earlyoom swap threshold the live swap total implies. Read-only, no sudo.
set -u
f=/var/swap/swapfile
active=no; grep -q "^$f " /proc/swaps && active=yes
infstab=no; grep -q "$f" /etc/fstab && infstab=yes
mem_kb=$(awk '/MemTotal/{print $2}' /proc/meminfo)
swap_kb=$(awk 'NR>1{s+=$3}END{print s+0}' /proc/swaps)
zram_kb=$(awk 'NR>1 && $1 ~ /zram/{s+=$3}END{print s+0}' /proc/swaps)
echo "swapfile exists:   $([ -e $f ] && echo yes || echo no)"
echo "swapfile active:   $active"
echo "swapfile in fstab: $infstab"
echo "RAM:               $((mem_kb/1024/1024)) GiB"
echo "swap total:        $((swap_kb/1024/1024)) GiB (zram $((zram_kb/1024/1024)) GiB)"
echo "earlyoom -s 25 needs swap free <= $((swap_kb/4/1024/1024)) GiB, i.e. >= $((swap_kb*3/4/1024/1024)) GiB swapped out"
cat /proc/swaps
[ "$active" = yes ] && [ "$infstab" = yes ]
