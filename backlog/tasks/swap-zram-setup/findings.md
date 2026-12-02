# Findings: swap-zram-setup

## Deferred

- scripts/swap-setup.sh:126 — gate retirement on systemctl is-enabled/is-active zramswap.service instead of the unit file existing — gap — manual — triaged: dismissed
- scripts/swap-setup.sh:125 — add a test that feeds retire_zram_service a fake /proc/swaps and /proc/meminfo and asserts it refuses below 2x headroom — gap — manual — triaged: dismissed
- scripts/swap-setup.sh:170 — run the headroom check before the restart and skip the restart when it fails or when retirement failed — flagged — manual — triaged: filed
- scripts/swap-setup.sh:187 — say the restart swapoffs zram0 and is guarded by the same headroom check — flagged — manual — triaged: filed
- scripts/swap-setup.sh:170 — run the MemAvailable vs zram0-used headroom check before restarting systemd-zram-setup@zram0.service, or skip the restart while zram0 is active and retire was refused — flagged — manual — triaged: filed
- scripts/swap-setup.sh:126 — gate retirement on whether zramswap.service is still enabled or active rather than only on the unit file existing — flagged — manual — triaged: dismissed

## Pending acceptance

- none

## Filed to backlog

- none

## Resolved

- none
