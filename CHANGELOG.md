# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `phonetab <name>` opens the directory zoxide finds for that name; with no name in `~` it shows zoxide's picker.
- fzf, installed with the zoxide category: draws the picker for `zi` and `z foo<space><tab>`, and adds Ctrl+R history search. `cd foo<space><tab>` opens the picker too.
- `phonetab` shell function and `phone` zellij layout: opens the current directory as a tab in a separate `phone` session, as one stack of shell, `BACKLOG.md` and extra shell, sized for an ssh terminal on a phone. `scripts/phone-nvim` opens the backlog without the neo-tree sidebar.

### Fixed
- `projtab` opened a second tab for a project whose tab carried a status emoji ("⚙️ name"); it now matches the name with or without one.

## [0.5.1] - 2026-12-02

### Fixed
- `scripts/swap-setup.sh`: a zram conf change no longer restarts `systemd-zram-setup@zram0` unguarded. The restart stops `dev-zram0.swap` (it `Requires=` the setup unit), swapoffing zram0, so it is now gated on the same free-RAM check as the zramswap retirement (`zram0_has_headroom`); when RAM is short the conf is installed and takes effect on next boot. The conf is also withheld while `zramswap.service` is still active, so zram-generator and zramswap never both claim zram0 at boot.

## [0.5.0] - 2026-12-02

### Added
- `scripts/swap-setup.sh` (install.sh prompt, default N): converges swap to zram via zram-generator at `ram / 2` (`etc/systemd/zram-generator.conf`, copied to `/etc`) plus an 8G swapfile in a `/var/swap` btrfs subvolume at lower priority, with its fstab line. Retires openSUSE's `systemd-zram-service` (zram at 100% of RAM, unconfigurable) only when free RAM is at least twice what zram0 holds. Standalone-runnable to re-apply after a snapper rollback reverts `/etc/fstab`. The zram restart on a conf change is not yet headroom-guarded (`swap-zram-restart-guard`).

### Changed
- earlyoom override: `-s 25` → `-s 40`. With zram at ram/2 making up ~60% of total swap, 40% free swap trips about when zram is full and the slow disk tier starts; at 25% earlyoom fired only after most of the swap had been used.
- `CLAUDE.md` names `make lint && make test` as the end-of-implementation check.

## [0.4.6] - 2026-12-02

### Fixed
- `.gitconfig`: GitHub auth is SSH-only. The `gh auth git-credential` helper is gone — it handed git the token of gh's *active* account regardless of repo, so pushes from the other account's repos failed with 403. `git@github.com:` URLs and pushes to `https://github.com/` now rewrite to the `github-hata` SSH alias; HTTPS fetches stay anonymous so public clones and plugin managers work without keys. `[include] ~/.gitconfig.local` moved above the rewrite so the work-tree rules (`github-raiz`, `github-blumar`) win: on equal-length matches git takes the first rule defined.

### Changed
- `docs/gitconfig-conditional-includes.md` matches the live setup: actual key filenames, the `~/.gitconfig.local` layout, `pushInsteadOf` in the work identity files, rule-order and gh-helper gotchas.

## [0.4.5] - 2026-12-02

### Changed
- `.bashrc`: prepends `~/.pi/agent/bin` to `PATH` when the directory exists (written with `$HOME`, and as an `if` so a missing dir doesn't leave a non-zero status for the first prompt).
- `.gitconfig`: `init.defaultRefFormat = reftable` for new repos (git ≥ 2.45; older versions ignore it).
- Toolkit: `lean-context` feature enabled; `statusLine` repointed to `.claude/tools/statusline/statusline.sh` (the old path was missing); the retired `CLAUDE_CODE_ADAPTIVE_THINKING` env, dead `ask` duplicates of `allow`/`deny`, stale `claude-toolkit`/`ct-okf` allows, retired toolkit entries and the `skill-facts` plugin dropped; stale `exclude` entries and the unread `.claude-toolkit-ignore` removed. git merge/rebase/reset/pull/push and gh pr create/comment/edit no longer prompt.
- `.claude-toolkit.json`: `landing.verify` set to `make lint && make test`, the gate `ct release prep` runs.
- `BACKLOG.json` migrated to the current backlog format: `relates_to` dropped (the depends-on link is now `bitwarden-cli-setup` blocked on `new-machine-tools`; soft links moved into notes), free-text sources prefixed `legacy:`.

### Fixed
- `install.sh`: sets `core.excludesfile` only when unset. Unconditionally, `git config --global` wrote through the `~/.gitconfig` symlink and replaced the tracked `~/.gitignore_global` with an absolute path.

### Notes
- A machine-specific `url.insteadOf` rewrite for the work GitHub account stays out of the tracked `.gitconfig`, in `~/.gitconfig.local`.

## [0.4.4] - 2026-10-30

### Added
- `scripts/proj-nvim` (linked to `~/.local/bin/proj-nvim` in the `zellij` group): opens `BACKLOG.md` with the neo-tree sidebar when present, else the directory. Zellij restores a pane by replaying its bare command, so the logic moved out of the layout's `bash -c` wrapper, which dropped its arguments on restore.

### Changed
- `project.kdl`: the nvim pane runs `proj-nvim`. The floating scratch pane is removed from the layout; `Alt f` (`ToggleFloatingPanes`) opens a floating shell in the pane's directory instead. Runtime-created floating panes are not part of zellij's session snapshot, so the layout-defined one could not be restored.
- `~/.config/zellij/config.kdl` is now a symlink to the tracked file. The tracked copy gains `support_kitty_graphics_protocol true`, which was live-only drift.
- Ghostty: `font-size = 10` set explicitly in `.config/ghostty/config`.
- `tests/test_links.sh`: expected `LINKS` count 15 → 16.

### Notes
- Verified by hand on a throwaway session: after `kill -9` of the zellij server, `proj-nvim` reopens in the restored cwd once the pane is run (zellij shows the command and waits for Enter; `attach -f` runs it on attach). The floating scratch pane opens in the right cwd via `Alt f`.

## [0.4.3] - 2026-10-28

### Added
- `install.sh`: **earlyoom** prompt (default Y). Installs the package and copies `etc/systemd/system/earlyoom.service.d/dotfiles.conf` to `/etc` (copied, not symlinked — a system service must not depend on a user checkout; `cmp` keeps re-runs sudo-free). The override prefers killing Python/Jupyter and avoids the compositor and PipeWire stack, so a runaway script dies before the desktop freezes instead of after minutes of swap thrashing.
- `wireplumber` link group (prompt, default N): `51-disable-libcamera.conf` disables WirePlumber's libcamera monitor. With both libcamera and v4l2 monitors on, the UVC webcam was exposed twice and the two contended for it — Teams in Firefox came up with no audio *and* no video after a previous call until the PipeWire stack was restarted. Defaults to no because it hides cameras that only work through libcamera (MIPI/IPU6).
- `.aliases`: `audiofix` restarts `wireplumber pipewire pipewire-pulse` as the manual fallback.

### Changed
- `tests/helpers.sh`: `sudo` is now stubbed alongside the tool stubs, so no install step (`configure_earlyoom`, `kde-setup.sh`'s `localectl`) can reach root during a test run. Answer stream extended to 14 prompts; pinned category and link-group lists updated.
- `.ct-state/` (local claude-toolkit state) is gitignored and untracked.

### Notes
- earlyoom acts only when available RAM ≤10% **and** free swap ≤25%, so a very large swap delays the kill. Pair it with modest swap (~8G); 32G only makes sense for hibernation.
- The libcamera diagnosis is inferred from logs (duplicate camera nodes, `link failed` / `proxy destroyed` errors), not from a captured failure. If a call still drops A/V, grab `wpctl status` and `journalctl --user -u wireplumber -n 50` before running `audiofix`.

## [0.4.2] - 2026-08-16

### Fixed
- `tests/test_links.sh`: the `GROUP_FLAGS` flag guard now strips **trailing** comments as well as full-line ones. 0.4.1 shipped this as a known limitation — a flag whose sole surviving mention in `install.sh` was a trailing comment on a code line (`foo=1  # INSTALL_NEOVIM`) false-passed as live code, so the group would silently stop linking (`group_enabled` fails closed) while the suite stayed green.

### Notes
- The strip is whitespace-anchored — `sed 's/[[:space:]]#.*$//'`, **not** a bare `s/#.*//`. `install.sh` has `#` inside two parameter expansions, `${fn#install_}` and `${#FAILED_LINKS[@]}`; the bare form truncates both lines mid-expansion. Neither names a flag, so the naive pattern would pass today by luck — the anchor is what makes it correct rather than lucky.
- The guard's match is still the loose `\b${f}\b` word-boundary form. The v0.3.9 anchored `^FLAG=true$` regression was not reintroduced.
- The whitespace anchor is a heuristic, not a parse; the argument for it is the verification, not the pattern's general correctness. Checked against every `#` in `install.sh`: the strip touches exactly four lines (`set -e` and three `pkg_install`), both parameter expansions survive intact, and all six link-gating flags still resolve to their two real references. There are no heredocs and no `#` inside string literals — a future `install.sh` edit introducing either on a line that also names a flag is the case that would break this, and re-running that diff is the diagnostic.
- No negative test was added. Asserting that a trailing-comment-only flag is reported missing would require extracting the strip into a callable helper, a structural change to a suite that is deliberately pure-assertion — too much for a P3 hole-closer. The rationale comment carries the intent instead.

## [0.4.1] - 2026-08-16

### Added
- `tests/test_links.sh`: new assertion that every `INSTALL_*` flag named in `GROUP_FLAGS` also appears as code in `install.sh`. This closes the gap 0.3.9 left open — that release's flag assertion is circular (it validates `GROUP_FLAGS` against declarations `links.sh` derives from `GROUP_FLAGS` itself), so a typo'd value like `[nvim]="INSTALL_NEOVIN"` declared itself and passed. The typo was still caught end-to-end by `tests/test_install.sh`; what is restored here is the fast unit-level guard that names the offending flag directly instead of surfacing as a missing symlink.

### Notes
- The match is deliberately loose — a bare word-boundary `grep` over `install.sh` with full-line comments stripped, **not** an anchored `^FLAG=true$`. 0.3.9 removed exactly that anchored form because it pinned `install.sh`'s formatting: a trailing comment or re-indent turned the suite red with no defect. Verified against re-indent, trailing comment, quoted value, `export` prefix and the `[ "$FLAG" = true ]` conditional form — all still match.
- Stripping comments is load-bearing, not tidiness: `install.sh`'s flag-declaration comment names all six flags in prose, so a match against the raw file would pass for a flag whose last real use was deleted.
- The assertion is one-directional (`GROUP_FLAGS` → `install.sh`) on purpose. The seven installer-gating flags gate installers rather than link groups and correctly have no `GROUP_FLAGS` entry, so the reverse check would fail on every one of them.
- Consequence for future work: a new link group whose `install.sh` prompt was never added now fails this suite. That is intended — the fix is to add the prompt, never to weaken the assertion.
- Known limitation: only *full-line* comments are stripped, so a flag surviving solely in a trailing comment on a code line would false-pass. `install.sh` has no such reference today.
- Proven against the defect it exists for: with `[nvim]="INSTALL_NEOVIN"` temporarily in `links.sh`, the suite exits 1 naming `nvim:INSTALL_NEOVIN`.

## [0.4.0] - 2026-08-16

### Added
- `docs/KEYBIND-MNEMONICS.md`: a cross-tool charter recording what each mnemonic letter is *supposed* to mean across zellij, nvim and broot. Defines a small enforced **core set** (`h/j/k/l` motion, `r` rename, `n` new, `x` close) and marks every other letter **held** or **contested** rather than inventing meanings to fill rows. Contested letters list their competing verbs inline; a `## Known deviations` table catalogs each remaining binding that contradicts the charter, keyed on bind text so rows survive line-number drift. Linked from the zellij, nvim and broot references.
- Charter rule: **shifting a motion key acts on the object, not the focus** — `H/J/K/L` open a pane in that direction, `Alt Shift h/l` move the tab. Previously an implicit coincidence between two unrelated binds; now the stated way to add a directional variant without spending a fresh letter.

### Changed
- Zellij pane mode: `r` is now **rename pane** (was `c`), matching tab mode's `r`. Directional new-pane moved from the ad-hoc `d`/`r` pair to the shifted motion keys `H/J/K/L`. `c` and `d` are left unbound rather than reassigned — `c` still has three live claims elsewhere (case-sensitivity, configuration, nvim's `<leader>c`) and no clear winner.
- Zellij global chords: tab reordering moved from `Alt i`/`Alt o` to `Alt Shift h`/`Alt Shift l`. `Alt i`/`Alt o` claimed `i` and `o` for *left* and *right*, which the motion axis already owns. Frees both; `i` drops to held (pin, sole claim), `o` loses one of four competing claims.
- Zellij move mode: cycling a pane through layout positions is now `Tab` / `Shift Tab`. `n` was redundant with the existing `Tab` bind and `p` had no forward counterpart.
- `docs/ZELLIJ-REFERENCE.md`: pane-mode and move-mode key tables updated to match; `Alt i`/`Alt o` row replaced.

### Notes
- **`Ctrl m`, `Ctrl i` and `Ctrl [` are documented as reserved — never bind them.** At the ASCII layer they *are* `Enter` (0x0D), `Tab` (0x09) and `Esc` (0x1B); only the Kitty keyboard protocol distinguishes them, so a bind works in Ghostty and silently does the wrong thing over SSH or in tmux. This config binds all three aliases in overlapping mode-space, so the clash is live rather than hypothetical. `Ctrl m` for *move* mode is the tempting case — right mnemonic, wrong trade-off — so the `Ctrl e`→move deviation row now explains why it has no clean fix instead of reading as low-hanging fruit.
- Two bindings contradict a core letter and are kept as **scoped exceptions**, not deviations: search-mode `n`/`p` (vim's next/prev — "new" is meaningless inside a search) and session-mode `d` = detach. Listed separately so the deviation table stays a work-list.
- The core set is deliberately small. A bind contradicting a **core** letter gets fixed; one contradicting a **held** or **contested** letter gets a deviation row and is left alone. That asymmetry is the whole policy — a set small enough to actually hold beats a comprehensive one nobody follows.
- Deviations went from 21 rows to 10. The remainder (chiefly `s` meaning stacked/sync/scroll/search/share, and the positional `Ctrl e`/`Ctrl o` mode-entry chords inherited from stock zellij) are recorded and deliberately unchanged.
- Verified with `zellij setup --check`, using a deliberately invalid key as a control — zellij accepts some key spellings it then never matches, so a bare "parses fine" proves less than it appears. `check-keybind-collisions.py` reports no collisions.
- Nothing enforces the charter automatically; a semantic checker is tracked in the backlog.

## [0.3.9] - 2026-08-16

### Changed
- `links.sh`: sourcing it now declares every `INSTALL_*` flag that `GROUP_FLAGS` names, defaulting each to `false`. Previously those six flags were declared in `install.sh` and coupled to `GROUP_FLAGS` by string only — renaming or typo'ing one on either side produced no error, since `group_enabled`'s indirect `${!flag:-}` reads an undefined name as empty and the group silently stops linking. Adding a link group is now one `links.sh` edit; `install.sh` only adds the prompt that sets the flag to `true`.
- `install.sh`: no longer declares the six link-gating flags (`INSTALL_STARSHIP`, `INSTALL_NEOVIM`, `INSTALL_ZELLIJ`, `INSTALL_GHOSTTY`, `INSTALL_RIPGREP`, `INSTALL_BROOT`). The seven installer-gating flags are unchanged — they gate installers rather than link groups, so `GROUP_FLAGS` has no opinion on them.
- `tests/test_links.sh`: the assertion that grepped `install.sh` for `^FLAG=false$` is replaced by one checking the real invariant (every `GROUP_FLAGS` flag is defined and `false` after sourcing). The old form pinned `install.sh`'s formatting, so a harmless reformat turned the suite red with no defect.

### Notes
- The declaration is assign-if-unset (`printf -v "$f" '%s' "${!f:-false}"`), not unconditional: a plain `declare -g "$f=false"` would reset a flag already set to `true`, so re-sourcing `links.sh` after `install.sh`'s prompts would silently disable every group.
- Trade-off accepted: an `INSTALL_*=true` inherited from the environment now survives sourcing, where the old unconditional `=false` reset it.
- Known gap: `tests/test_links.sh`'s flag assertion is now circular — it validates `GROUP_FLAGS` against declarations derived from `GROUP_FLAGS` itself, so a typo'd flag value no longer fails that suite. `tests/test_install.sh` still catches it end-to-end (the group stops linking and the link-set assertion fails), so `make test` remains red on a typo; only the unit-level guard was lost. Tracked in the backlog.

## [0.3.8] - 2026-08-16

### Added
- Neovim: treesitter folding in `sh`, `python` and `yaml` buffers via new `after/ftplugin/{sh,python,yaml}.lua`, matching the settings already used in `json.lua`/`markdown.lua` (`foldmethod=expr`, `vim.treesitter.foldexpr`, `foldlevel=99`, `foldcolumn=1`). Previously `za`/`zo`/`zc` were silent no-ops in those buffers — no folds, no error, no feedback.
- `yaml` added to the treesitter parser install list; without it a `yaml` ftplugin would render a fold column with zero folds.
- `docs/NVIM-REFERENCE.md`: new `## Folding` section covering all five folding filetypes, the `zc`/`zo`/`za` keys, and what adding a new filetype requires. Also closes a pre-existing gap — `json` folding was never documented.

### Changed
- `docs/NVIM-REFERENCE.md`: the markdown section no longer claims folding exists in a `.md` buffer "and nowhere else" — that scope now correctly applies to heading navigation only.

## [0.3.7] - 2026-08-12

### Added
- `install.sh`: cron (cronie) prompt — installs the package and enables `cron.service`. Tumbleweed doesn't ship with cronie enabled by default; without it, scheduled tasks silently never run.

## [0.3.6] - 2026-08-11

### Fixed
- shellcheck SC2329 ("function never invoked") now disabled repo-wide via `.shellcheckrc` instead of per-function inline directives. shellcheck cannot trace indirect dispatch through `"$@"` after `shift` (the `run_step` pattern) and exits non-zero despite SC2329 being info-level — both `make lint` and the commit hook failed without workarounds. New scripts using `run_step`-style dispatch no longer need inline disables.

## [0.3.5] - 2026-08-11

### Changed
- `scripts/check-keymap-docs.py`: setup-table mappings (neo-tree `window.mappings`, cmp `mapping` preset, telescope `defaults.mappings`) are now included in drift detection. Previously these were invisible to the `vim.keymap.set` hook and listed in a static `NVIM_NON_KEYMAP_SET` exemption set that suppressed false STALE reports — meaning drift in them was never caught. The script now consumes the `setup_table` dict from `all_nvim_chords()`, removes the exemption set entirely, and drops the `exempt` parameter from `report()`.
- `scripts/check-keymap-docs.py`: `canon()` maps `CR` → `Enter` so cmp's `<CR>` matches the doc's `Enter` notation.
- `docs/NVIM-REFERENCE.md`: telescope in-picker keys (`Ctrl-j`/`k`, `Ctrl-y`, `Ctrl-a`, `Alt-a`) moved from prose into a checked table. cmp preset defaults (`Ctrl-n`/`p`, `Up`/`Down`, `Ctrl-e`, `Ctrl-y`) added to the completion table.

### Notes
- `cmp.lua` added to `NVIM_OWNED` — the setup-table extraction reports it by that filename but it wasn't previously listed since cmp keys only came through the (now-removed) exemption set.
- cmp's `preset.insert()` merges custom keys with built-in defaults (`Ctrl-n`/`p`, `Up`/`Down`, `Ctrl-e`, `Ctrl-y`), so the extraction captures all of them. These are standard vim completion keys worth documenting; they're now drift-checked like any other setup-table key.
- Telescope defaults (`Enter`, `Ctrl-x`, `Ctrl-v`, `Esc`, `Ctrl-c`, `Ctrl-/`) are not in our setup table — they remain in the prose intro and are out of scope for the checker.

## [0.3.4] - 2026-08-11

### Fixed
- `scripts/check-keymap-docs.py`: nvim sample filetypes are now derived from `.config/nvim/after/ftplugin/*.lua` instead of a hardcoded list. Buffer-local maps (LSP, gitsigns, ftplugin bindings) only attach in a buffer of the matching filetype, so a filetype missing from the sample list was invisible to drift detection no matter what it bound — this already happened once, with markdown's `]]`/`[[` bindings going undocumented until 0.2.4 hand-added a markdown sample. `ftplugin_samples()` globs the directory and synthesizes one empty temp file per filetype found, so a new ftplugin file is picked up automatically on the next run.

### Notes
- This closes sample *coverage* (which filetypes get a buffer at all), not source-file *attribution* — a new `after/ftplugin/<ft>.lua` binding still needs to be added to `NVIM_OWNED` for its keys to be checked rather than reported MISSING. `keymap-check-setup-tables` (plugin setup-table mappings, a separate blind spot) remains open.
- `ftplugin_samples()`'s temp-file suffix is the ftplugin file's stem, which only works because it currently equals a nvim-detectable extension for all three filetypes (json/lua/markdown). A future ftplugin whose filetype name isn't also a valid extension (e.g. `gitcommit`) would need a differently-named sample to attach — flagged in-code rather than fixed, since it doesn't affect anything bound today.

## [0.3.3] - 2026-08-11

### Added
- `scripts/check-keybind-collisions.py`: cross-references zellij's global binds (`shared_except`/`shared_among`/`normal` sections) against nvim's normal- and insert-mode chords, in addition to the existing ghostty check. Zellij intercepts a chord before nvim, running as a zellij pane, ever sees it — this already caused a silent regression once (telescope's `Ctrl-n`/`p`/`t`/`q` remap in 0.1.23) that surfaced only as a dead key someone noticed by friction. nvim chords are pulled from both `vim.keymap.set` and plugin setup tables (telescope, neo-tree, cmp).
- `scripts/_nvim_chords.py` — shared headless-nvim chord extractor, used by both `check-keybind-collisions.py` and `check-keymap-docs.py` (refactored off its own inline extraction).

### Notes
- Setup-table capture (telescope/neo-tree/cmp mappings passed as `setup()` config, invisible to `vim.keymap.set`) patches Lua's global `require` rather than the plugin module directly: lazy.nvim itself is `require()`'d from `init.lua`, so nothing is requirable yet at the point a `--cmd`-installed hook runs. The wrapper intercepts the module the moment anything first requires it and patches `setup` (or, for `nvim-cmp`, the `__call` metamethod its `setup` table uses) before that plugin's own config can call it.
- Current config is collision-free — this only adds the check.

## [0.3.2] - 2026-08-10

### Fixed
- `.config/nvim/lua/plugins/telescope.lua`: `Ctrl-j` / `Ctrl-k` now move through picker results. They were documented as the navigation keys in 0.1.23 — when zellij's interception of `Ctrl-n` / `Ctrl-p` was worked around — but never actually bound, so the picker had no working navigation at all. Both are overrides of live upstream binds, not gaps: telescope sets `Ctrl-j` to `actions.nop` (deliberately disabled, to keep newlines out of the prompt) and `Ctrl-k` to `preview_scrolling_right`.

### Changed
- `docs/nvim-learning.md`: the rotation table tracks position instead of numbering weeks. Discovery and the telescope pickers are marked done, in-file movement is current, and quickfix moved below text objects and jumping — the keys were never the obstacle there, having a real multi-file edit to practice on was.
- `docs/nvim-learning.md`: `f<char>` documented as line-scoped, with `,` and `F`/`T`, plus the operator pairing (`df,` through, `ct)` up to) in the text-objects section. It composes with operators and leaves the last-search pattern alone, which is what separates it from `/<char>`.

### Notes
- Losing `preview_scrolling_right` to the `Ctrl-k` override is a deliberate trade: the preview sets `wrap = true`, so there is little to scroll horizontally.
- Corrected in the same doc: `q` does not close a picker in normal mode. `Esc` does — it is bound to `close`, so a second `Esc` after entering normal mode exits.
- Verified against telescope's `default_mappings` table in `lua/telescope/mappings.lua` rather than from memory; every other in-picker key the doc lists checks out.
- Folding is configured only for markdown and json, so `za` / `zo` / `zc` silently do nothing in `.sh` and `.py` buffers. Filed as `nvim-folding-sh-py` (P1) rather than fixed here.

## [0.3.1] - 2026-08-06

### Fixed
- `.gitconfig`: `user.name`/`user.email` sat in the tracked file since the very first gitconfig commit (`12d5583`), unlike the `includeIf`/`insteadOf` multi-account plumbing added later (`0c17968`), which was already designed to be public-safe. Moved personal identity to untracked `~/.gitconfig.local`, pulled in via `[include] path`, so the tracked file no longer leaks a real name/email.

### Notes
- Same untracked-sidecar pattern already used for the `raiz`/`blumar` per-tree identity overrides — this just closes the one gap those never covered.
- Resolves the `gitconfig-sanitize-if-public` backlog item.

## [0.3.0] - 2026-08-06

### Added
- `install.sh`: `INSTALL_KDECONNECT` category for KDE Connect (phone integration — file transfer, clipboard sync, remote input, Run Commands). Defaults to **N**, same as KDE settings: desktop-only, needs Plasma's device-pairing UI, so a headless box, WSL, or GNOME should not get it by accepting every default.
- `design/` — brainstorm and decision docs, starting with the credential-and-tooling repo-split notes (dotfiles vs. a separate machine-setup repo vs. Bitwarden/`rbw` as the credential-bootstrap step between them).

### Notes
- `tests/helpers.sh` and `tests/test_install.sh` answer stream and pinned category list extended in lockstep for the new prompt, per the CLAUDE.md rule.

## [0.2.4] - 2026-08-10

### Added
- `.config/nvim/lua/plugins/render-markdown.lua` — in-buffer markdown rendering. Draws headings, bullets, checkboxes, tables, code blocks, and callouts as virtual text over the buffer; the file on disk is never touched. Picked over browser-based previewers (peek.nvim, markdown-preview.nvim) because it needs no Deno or Node runtime — the `markdown` and `markdown_inline` treesitter parsers it depends on were already installed.

- `docs/NVIM-REFERENCE.md`: a **Markdown** section. Covers the new rendering plus the `]]` / `[[` heading navigation and treesitter section folding from `after/ftplugin/markdown.lua` — those keys have existed since the ftplugin was written but were documented nowhere, so reading the config was the only way to find them.

### Fixed
- `scripts/check-keymap-docs.py`: buffer-local markdown keys were invisible to the drift check, which is why `]]` / `[[` could go undocumented without ever being reported. Two causes, both fixed:
  - The `--sample` file it opens was a single Python file. Buffer-local maps only attach in a buffer of the matching filetype, and no one buffer attaches them all — the LSP keys need Python, the ftplugin keys need markdown. `--sample` is now repeatable and defaults to one of each, with the results merged.
  - Keymap attribution truncated the definition site to a basename, so this repo's `after/ftplugin/markdown.lua` was indistinguishable from Neovim's own `runtime/ftplugin/markdown.lua`. Both bind `]]` / `[[` (ours load second and win) and the runtime copy also binds `gO`, so a basename match either pulled in a built-in that this doc does not cover or attributed ours to the runtime. `ftplugin` sources are now qualified `after/` or `runtime/` by path segment.

### Notes
- Two non-default plugin options: `heading = { width = "block" }` stops headings spanning the full window, and `render_modes = { "n", "c" }` keeps rendering off in insert mode so editing always shows raw markdown.
- Cosmetic only — no HTML output and no mermaid rendering. Diagrams still need a browser-based previewer or the `mmdc` CLI.
- Verified by opening a probe file headless and reading the extmarks under the `render-markdown.nvim` namespace: 24 marks, including the bullet `●`, checkbox `󰄱`, and table box-drawing characters.
- The attribution fix keys off the `/after/ftplugin/` path segment rather than `stdpath("config")`: `~/.config/nvim` is a symlink into this repo, so Lua sources resolve to the repo path and a comparison against the config root never matches.
- Drift check is back in sync at 43 keys (41 before, plus `]]` and `[[`).
- Backlog: added `keymap-check-sample-coverage` (P3). The `--sample` fix closes the markdown gap but the filetype list is still hand-maintained, so a future `after/ftplugin/<ft>.lua` stays invisible until someone adds a sample of that filetype. Distinct from the existing `keymap-check-setup-tables`, which covers mappings passed as plugin setup config.

## [0.2.3] - 2026-08-10

### Removed
- `.config/zellij/config.kdl`: the entire `tmux` mode and its `Ctrl b` prefix — roughly twenty binds duplicating navigation, pane splitting, and tab switching that zellij's own modes already cover. The compat layer existed for tmux muscle memory that is no longer in use, and it held `Ctrl b` hostage as a prefix key.

### Changed
- `.config/zellij/config.kdl`: two binds that lived in `shared_among` blocks with `tmux` moved into the modes that own them — `x` → `CloseFocus` is now a `pane` mode bind (`Ctrl p` `x`), and `d` → `Detach` is now a `session` mode bind (`Ctrl o` `d`). Removing `tmux` alone would have deleted both, since neither had a home outside the shared blocks.

### Notes
- `Ctrl b` is no longer a mode prefix, but it is not unbound: scroll mode still binds it to `PageScrollUp`, which predates this change and does not collide.
- The remaining duplicate letters across modes (`d` in `pane`/`session`/`scroll`, `x` in `pane`/`tab`) are not collisions — zellij scopes binds per mode.

## [0.2.2] - 2026-08-06

### Added
- `scripts/kde-setup.sh` — applies KDE Plasma desktop settings: BreezeDark color scheme, Breeze widget style, breeze icons, and the `us`/`altgr-intl` keyboard layout. Dispatched from `install.sh` behind a new "KDE settings" prompt, and runnable standalone to re-apply after a Plasma reset. Idempotent; self-skips on WSL and on any machine without `kwriteconfig6`.
- `install.sh`: `INSTALL_KDE` category. Defaults to **N**, unlike every other prompt — it is the only category that is desktop-only and writes system state (`localectl` needs sudo), so a headless box, a WSL install, or a GNOME desktop should not get it by accepting every default.

### Fixed
- `tests/helpers.sh`: the install answer stream was newline-separated (`$'y\ny\n…'`), but `prompt_category` reads with `read -n 1`. Each separator newline was consumed as the *next* prompt's answer, leaving an empty `REPLY` — so every answer landed one prompt late. The `[Y/n]` defaults masked it completely, since `prompt_category` treats empty as yes. Adding the first `[y/N]` prompt exposed it: empty means *no* there, and the KDE category silently never ran. Stream is now one character per prompt with no separators.

### Changed
- Keyboard layout is no longer documentation-only. `docs/BOOTSTRAP.md` section 6 becomes "Desktop settings (native KDE)" and points at the script; the manual `localectl` command stays for non-KDE desktops, where the script skips itself.

### Notes
- These settings are applied as commands, not symlinks, and `CLAUDE.md` records the rule: symlink only files *we* own. Plasma regenerates `kdeglobals` on every settings change — it holds the fully-expanded `[Colors:*]` blocks derived from the active scheme plus a `ColorSchemeHash` — so a symlink there would have Plasma writing back into this repo. `kxkbrc` alone would symlink cleanly, but splitting the two across mechanisms is worse than one script covering both.
- `try_sudo` and `apply_colorscheme` carry `SC2329` disables. Both are invoked through `run_step "$@"`, which shellcheck cannot trace; the pre-commit hook stashes unstaged files and lints each script in isolation, so it flags them where `make lint` does not.
- The live run on this machine applied the theme and `kxkbrc` but could not complete `localectl set-x11-keymap` — sudo had no TTY to read a password from. That is the intended failure path: the step reports itself, prints the manual command, and the script continues rather than aborting.

## [0.2.1] - 2026-08-05

### Fixed
- `.claude/settings.json`: the four grouped guard hooks pointed at `.claude/hooks/*.sh`, but upstream moved them to `.claude/hooks/dispatchers/`. `grouped-bash-guard`, `grouped-edit-guard`, `grouped-write-guard`, and `grouped-posttooluse-bash-scan` were all resolving to missing files and running as silent no-ops. The failure is invisible from the outside — a guard that never fires looks identical to a guard with nothing to complain about.
- `.claude/settings.json`: `Bash(claude-toolkit:*)` in `permissions.allow` was broad enough to swallow `claude-toolkit sync`, which the template deliberately gates behind `ask`. Replaced with the seven granular subcommand allows (`backlog`, `docs`, `eval`, `lessons`, `send`, `version`, `version-main`) and moved `sync` to `ask`.

### Added
- `.claude/settings.json`: `CLAUDE_TOOLKIT_PROFILE` env var and `Bash(git restore:*)` permission, both from the toolkit template.
- `.gitignore`: `output/plans/`.

### Notes
- `PROJECT_ROOT` is set in the gitignored `.claude/settings.local.json`, not the tracked `settings.json`. Claude Code passes `env` values through literally, so the template's `"$(pwd)"` never expands, and a resolved path in a tracked file would be wrong on every other clone of a repo whose whole purpose is cloning. Consequence: `setup-toolkit`'s check 8 will keep reporting `MISSING_ENV: PROJECT_ROOT` — it only reads `settings.json`.
- Declined from the toolkit template: `.claude/mcp.json` (both servers ship `disabled: true`) and `.github/PULL_REQUEST_TEMPLATE.md`.

## [0.2.0] - 2026-08-05

### Added
- `docs/DUAL-BOOT-TUMBLEWEED.md` — Phase -1: Intel VMD / RST pre-check. With VMD enabled the installer boots to GRUB, prints a load error and falls back to the firmware boot menu, or reaches the partitioner with no disks visible. Reads as a bad USB write; it isn't. Covers the Device Manager check, the Acer **Ctrl+S** unhide for the hidden BIOS entry, and the `bcdedit` route with both traps that cost time here.
- `docs/DUAL-BOOT-TUMBLEWEED.md` — NVIDIA section. Tumbleweed's kernel outruns `NVIDIA:repo-non-free`: on 2026-08-05 the newest G06 kmp targeted kernel 6.12.9 against a running 7.1.5, so `modprobe nvidia` reports "module not found". openSUSE's own `nvidia-open-driver-G07-signed-kmp-meta` in `repo-oss` tracks the kernel and ships prebuilt and signed — under Secure Boot the *absence* of a MOK prompt is correct, not a failure.
- `docs/DUAL-BOOT-TUMBLEWEED.md` — read-only snapshot trap. If GRUB's default entry lands on a snapper snapshot, installs succeed and then vanish on reboot. Tell is `btrfs subvolume get-default /` naming `.snapshots/N/snapshot`; fix is `snapper rollback`. Notes that the post-rollback default still reads `@/.snapshots/N/snapshot` with a new N — that is the correct end state, not a failed rollback.
- `docs/DUAL-BOOT-TUMBLEWEED.md` — a Machines section recording per-machine facts and the deviations each forced.

### Changed
- `docs/DUAL-BOOT-TUMBLEWEED.md`: machine-specific facts moved out of the header into Machines, leaving Phases 0–4 as the general procedure. The header previously described one desktop's disk as though it were the guide's premise.
- Phase 4 installs the G07 open signed kmp directly, replacing the `addrepo` + `install-new-recommends` recipe that led into the G06 dead end.

### Notes
- Second machine bootstrapped from this repo (Acer Nitro V15, RTX 5060). `install.sh` ran clean on bare-metal Tumbleweed apart from playwright's chromium fetch, which is a network step nothing else depends on.
- The two machines disagreed on NTFS shrinking, so the guide can't state one rule: the desktop's Disk Management capped at ~5 GB with 144 GB free (unmovable `$UsnJrnl`/`$MFT` metadata) and needed an offline resize from the installer; the Nitro shrank 800 GB from Windows without complaint.
- Disabling VMD did not require the Safe Mode dance the usual advice prescribes — Windows loaded `stornvme` by itself after the BIOS flip. Documented as "try the plain flip first", with Safe Mode as fallback, since the fallback's own failure modes (Hello disabled so PIN login fails; `{current}` in WinRE resolving to the recovery environment, not the install, so `bcdedit /deletevalue {current} safeboot` reports "element not found" while the flag sits under `{default}`) cost more time than the switch itself.
- GRUB installed correctly but the Acer firmware listed the openSUSE entry with a **blank label** below Windows. Easy to read as a failed bootloader install when it's an ordering problem.

## [0.1.23] - 2026-08-02

### Added
- nvim: which-key group labels (`<leader>f` find, `h` git hunk, `b` buffer, `y` yank path, `c` code), a 300ms popup delay, and the built-in presets (`g`, `z`, registers, marks) so discovery covers vim itself rather than only this config's leader maps. `<leader>?` opens the full keymap view.
- `scripts/check-keymap-docs.py`: reports drift between the keys the nvim config binds and the keys `docs/NVIM-REFERENCE.md` documents — `MISSING` (bound, undocumented) and `STALE` (documented, unbound). `--self-test` covers the doc's key notations without launching nvim.
- `docs/nvim-learning.md`: in-picker behavior, motions, the operator + text-object grammar, a weekly rotation and drills — the material a keymap table can't carry.

### Changed
- nvim: telescope uses the `flex` layout strategy, flipping to a stacked vertical layout below 130 columns. The stock `preview_cutoff` of 120 crushes or drops the preview in a pane narrower than that, and a quarter-width pane on a wide monitor lands near 95 columns. Preview lines wrap instead of truncating; the float takes 98% of the pane.
- nvim: `desc` added to the LSP, gitsigns and split-navigation maps. Descriptions are load-bearing beyond documentation — which-key and the `<leader>fk` picker both render them, so an undescribed map is an invisible one.

### Fixed
- nvim: telescope's `<C-n>`/`<C-p>`/`<C-t>`/`<C-q>` never reached nvim. Zellij binds them in `shared_except` blocks, which apply in normal mode (resize, pane and tab modes, and Quit). Navigation moves to `<C-j>`/`<C-k>`, new-tab to `<C-y>`, send-to-quickfix to `<C-a>` (`<M-a>` for selected only). `<C-q>` was the costly one: it is the entry point to the quickfix sweep.

### Notes
- The drift check does not rewrite the reference doc. Its hand-written descriptions are richer than the config's `desc` strings ("Find files (incl. hidden, excludes `.git`)" vs "Find files") and worth keeping; what rots is the key *set*, so that is what is compared.
- Keymap attribution is by definition site, captured by wrapping `vim.keymap.set` before `init.lua` loads. `debug.getinfo` on the callback reports where the *handler* was written, so `set("n", "gr", builtin.lsp_references)` would be blamed on telescope's `actions.lua` rather than the file that bound the key.
- The dump opens a real file and fires `User VeryLazy` by hand. Buffer-local maps (LSP, gitsigns) do not exist in a bare instance, and lazy.nvim triggers `VeryLazy` off `UIEnter`, which never fires under `--headless` — which-key and its `<leader>?` stayed unloaded and looked unbound. That gap was real: `<leader>?` was undocumented until the check caught it.
- Plugins taking mappings as setup config (neo-tree's `window.mappings`, cmp's preset, telescope's `defaults.mappings`) are invisible to the check — see `keymap-check-setup-tables`.
- `docs/nvim-learning.md` is deliberately excluded from the check: most of its keys are nvim built-ins this config never binds, so every one would report `STALE`.

## [0.1.22] - 2026-08-02

### Added
- nvim: mappings that yank a file's path. `Y` (relative to cwd) and `gy` (absolute) in neo-tree, `<leader>yp` / `<leader>yP` for the current buffer. Each writes both `"` and `+` and echoes the path via `vim.notify`.
- `docs/NVIM-REFERENCE.md`: the four new binds, under the neo-tree section and a new "Paths — current buffer" section.

### Notes
- Neo-tree ships no path-yank mapping at the pinned commit. Its `y` is `copy_to_clipboard`, which stages a node for `paste_from_clipboard` — a file operation, not a string yank — and `M.copy` is copy-to-destination. Neither produces a path, so this is new behavior rather than a rebind.
- `clipboard=unnamedplus` does not cover these. It redirects *implicit* yanks (`y`, `dd`), not explicit `setreg()` calls, so the `+` register is written explicitly. Verified by seeding `+` with a sentinel and confirming all four mappings overwrite it.
- `Y` on the tree's root row yields an absolute path: `fnamemodify(cwd, ":.")` cannot relativize cwd against itself and returns it unchanged. Nested nodes are relative as expected.
- `Y` shadows builtin yank-line inside the neo-tree buffer only; the mapping is buffer-local, so `Y` is untouched in normal buffers.

## [0.1.21] - 2026-07-29

### Removed
- `install.sh`: `$DISPLAY`/`$WAYLAND_DISPLAY` headless detection, the "Headless environment detected" notice, and the `if [ "$HEADLESS" = false ]` gate around the Ghostty and Nerd Fonts prompts. Both are now unconditional prompts, and `GROUP_FLAGS` in `links.sh` is the sole encoding of group gating. `tests/helpers.sh`'s `expected_dests` no longer needs its `ghostty) continue` skip arm — it derives purely from `LINKS`.

### Changed
- `install_nerd_fonts` is now shaped like its 14 peers. It opens with a fontconfig precondition (missing `fc-list` reports a platform dead end and returns non-zero into `FAILED_INSTALLS`, rather than downloading fonts nothing can resolve) followed by a door-level idempotence check — an `fc-list` query standing in for the peers' `command -v <tool> && return 0`, since fonts have no binary to probe. It was also the only installer called bare; it now routes through `run_install`, so a failure is collected and reported instead of aborting the run.
- `tests/helpers.sh`: the harness no longer forces headless via `env -u DISPLAY -u WAYLAND_DISPLAY`. GUI installers are neutralized the same way as every other installer — PATH stubs — with `ghostty`, `fc-list`, `fc-cache`, and `unzip` added. The `fc-list` stub reports both fonts present rather than exiting silently; a bare `exit 0` stub would leave `grep -qi` unmatched and fall through to `curl`.
- `docs/agent/identity.md`, `README.md`: supported package managers are now described as the only OS detection the repo does. An environment-specific need is an explicit flag, never sniffed from the environment.

### Notes
- This is a coverage fix as much as a de-duplication. The suite forced headless, so it tested a branch no real install takes — since the move off WSL every install takes the GUI path, which left `install_ghostty`, `install_nerd_fonts`, and the ghostty symlink with zero coverage. `tests/test_install.sh` now asserts ghostty is linked like any other group.
- Zero network calls, verified rather than assumed: the suite passes under `unshare --map-current-user -n`. The `fc-list` stub was independently confirmed to cause the early return — `install_nerd_fonts` returns 0 without creating `$HOME/.local/share/fonts`, whose `mkdir` precedes `curl`, so the download is unreachable. Note `unshare -rn` does not work for this: `-r` maps the uid to root and `install.sh` refuses to run as root, so it fails for an unrelated reason.
- Accepted regression: an install over SSH on a display-less machine now prompts for and installs a terminal emulator and fonts. Deliberate — no headless install targets remain. If that changes, the replacement is an explicit `--headless` flag, not restored `$DISPLAY` sniffing.
- `tests/test_uninstall.sh` case 2 plants a user-owned link at a path we manage. It used ghostty's path on the premise that install never linked it; that premise is now false, so it overwrites the managed ghostty link with `/etc/hostname` instead. The probe has to stay at a managed path — `uninstall.sh` only visits paths named in `LINKS`, so a link elsewhere is never seen and the case would go vacuous. What makes it foreign is the target, not the location.
- `links.sh` and `tests/test_links.sh` are byte-unchanged. The goal was reached by deleting the competing encodings, not by adding a `GUI_ONLY_GROUPS` array to the file that owns symlinks.
- Also dropped a latent `set -e` tripwire introduced mid-branch: the new guard's `[ "$all_present" = true ] && return 0` would have aborted the script when false, surviving only because `run_install` suspends `set -e` for its callee. It is an `if` now.

## [0.1.20] - 2026-07-29

### Changed
- `links.sh`: carries a `GROUP_FLAGS` registry mapping each link group to the `INSTALL_*` flags that gate it, plus a `group_enabled` predicate. The group→flag mapping previously existed twice in `install.sh` — once as gated `link_group` calls, once as a gated `verify_group` line 40 lines away — and the two could drift. Adding a config category is now genuinely one `LINKS` line plus one `GROUP_FLAGS` entry, both in `links.sh`, with no `install.sh` edit.
- `install.sh`: the six interleaved `link_group` calls, the broot-only link block, and the eight-line verify block are replaced by `link_groups` and `verify_groups`, which loop over groups in `LINKS` order and gate on the same predicate. Linking now runs once after all tool installers rather than interleaved with them; no `install_*` function reads a config that gets symlinked, which is what makes the move safe.
- `CLAUDE.md`, `docs/agent/identity.md`: the "one line in `links.sh` covers everything" claim was true only for a config joining an existing group. Both now describe the new-category case accurately, and the prohibition on hand-written link calls in `install.sh` extends to `link_group`/`verify_group`.

### Fixed
- `install.sh`: `git config --global core.excludesfile` is guarded by `[ -f "$HOME/.gitignore_global" ]`, and that file is a `core` symlink. The guard now runs after linking. Previously it happened to pass because `link_group core` ran three lines earlier; with linking moved to the end of the install phase it would have silently no-opped on a first-ever install, while still passing on any re-install — the failure mode that hides from anyone testing on their own machine.
- `install.sh`: dropped a latent `set -e` tripwire. `[ "$INSTALL_BROOT" = true ] && verify_group broot` was the last statement of the verify block and evaluated to rc=1 when the flag was false, surviving only because another `echo` followed it.

### Notes
- The refactor is provably link-set-preserving: `tests/test_install.sh` compares the produced symlinks against `LINKS` in both directions, and group iteration follows `LINKS` order so the link sequence is byte-identical to the old hand-written call order. Verification independently compared the new gating against the old inline gating across all 64 flag combinations × 7 groups with zero mismatches.
- The flag coupling is now by string — `links.sh` names `INSTALL_*` variables resolved indirectly via `${!flag:-}`. Renaming a flag in `install.sh` would produce no error; the group would just silently stop linking. `tests/test_links.sh` mitigates this by asserting every `GROUP_FLAGS` flag appears in `install.sh`'s initializer block, and that `GROUP_FLAGS` keys match `LINKS` groups in both directions.
- `group_enabled` fails closed: an unregistered group is never linked. Not-linking is recoverable by re-running; wrongly-linking is not, since `link_file` backs up and replaces real user files.
- `uninstall.sh` is untouched and deliberately stays generic over `LINKS` — it removes every managed link regardless of which categories were installed, so `GROUP_FLAGS` is inert there.
- `tests/helpers.sh` was deliberately not modified: `expected_dests` and `accepted_categories` are the regression signal, and changing them would have invalidated the evidence that the refactor is behavior-preserving.

## [0.1.19] - 2026-07-29

### Changed
- `.bashrc`: the file-level `# shellcheck disable=SC1090,SC1091` from v0.1.18 is replaced by per-line `# shellcheck source=/dev/null` on the five optional tool init files (aliases, cargo, nvm ×2, `.local/bin/env`) plus broot. The git-completions source (`/usr/share/bash-completion/completions/git`) is a constant, package-owned path and is now left checked, so a path that moves upstream gets reported instead of silently waived. Closes the follow-up left open in v0.1.18's Notes.
- `.pre-commit-config.yaml`: corrected the shellcheck hook's comment. It attributed SC1090/SC1091 suppression to `# shellcheck shell=bash`, which only settles SC2148 — the source notices came from the file-level `disable` this release removes. It also implied `.aliases` needed the same handling; `.aliases` has no `source` statements, so those notices never arise there.

### Fixed
- `.bashrc`: the `.local/bin/env` line tested `"$HOME/.local/bin/env"` but sourced `"$HOME/.local/share/../bin/env"`. Both resolve to the same file, so this is not a behavior change — the guard was never checking a different path than it sourced — but the mismatch read as a typo.

### Notes
- Coverage was verified rather than assumed: pointing the git-completions source at a nonexistent path makes SC1091 fire, confirming the line is genuinely checked and not passing by accident. The pre-commit hook runs `shellcheck -x`, matching how the check was verified.
- Broot's launcher was the one source v0.1.18's Notes did not enumerate (it listed four optional sources; there are five, plus `~/.aliases`). It resolves from `$HOME` like the rest and gets the same per-line directive.
- The two nvm lines still use upstream's `&& \.` pattern verbatim, unchanged for the reason given in v0.1.18: editing them means diverging from what nvm re-appends on reinstall.

## [0.1.18] - 2026-07-29

### Changed
- `.pre-commit-config.yaml`: the shellcheck hook now covers `.bashrc` and `.aliases`. Its `files:` regex had excluded shell *config* since v0.1.15 on the grounds that SC2148 (no shebang) and SC1090 (non-constant source) are inherent to a sourced file. That reasoning was sound but rested on unverified evidence — see Notes. Both files are now clean under the same hook that gates the scripts.
- `.bashrc`, `.aliases`: carry `# shellcheck shell=bash`, matching how `links.sh` and `tests/helpers.sh` already declare themselves as sourced-not-executed.

### Fixed
- `.aliases`: the dircolors line used `test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"`, which is not if-then-else — the fallback `eval` also runs when the first one fails, not only when the file is unreadable. Rewritten as `if/then/else`. Benign in practice (falling back to default colors is the sane outcome either way), but it was a real finding that the hook exclusion had been hiding.

### Notes
- The exclusion's premise was correct; its evidence was not. When it was written, `.bashrc` could not be read in-session — a secrets guard blocks reading shell init files — so only 2 of its 6 findings were ever classified. The other 4 were assumed benign. Linting a file is not reading it, which is what made this resolvable: `shellcheck` produced a verdict on `.bashrc` without its contents entering the session. All 4 turned out to be SC1091 "not following" on optional tool init files (cargo, nvm ×2, `.local/bin/env`), each already guarded by a `-f`/`-s` test and absent by design on a machine without that tool.
- `-S warning` was the tempting cheap fix and does not work: SC2148 is severity *error*, so it survives the filter and `.bashrc` still fails. It would also have dropped info-level checks on `install.sh` and `tests/`, trading existing coverage for new. Two comment lines were the smaller change.
- `disable=SC1091` is file-level on `.bashrc`, which is blunter than ideal — the git-completions source (`/usr/share/bash-completion/completions/git`) is a constant, resolvable path, so a genuine breakage there now goes unreported. Accepted for now; the tighter alternative is per-line `# shellcheck source=/dev/null` on the four optional sources, left for if that path ever changes.
- The two nvm lines use the same `&& \.` pattern rewritten in `.aliases`, and were left alone: they are upstream's installer output verbatim, and editing them means diverging from what nvm re-appends on reinstall.

## [0.1.17] - 2026-07-29

### Added
- `scripts/dev-setup.sh` and `make dev-setup`: installs what working on this repo requires — `shellcheck` (the `language: system` pre-commit hook) and `pre-commit` (`make lint`, `make check-secrets`) — then chains into `make install-hooks`. Closes the gap noted in v0.1.15: a fresh clone hit `Executable shellcheck not found` on its first commit, because `install.sh` installs neither tool and no doc mentioned either. Idempotent; a run on a set-up machine is a no-op.

### Changed
- `CLAUDE.md`: added a **Bootstrap vs Dev Tooling** section. `install.sh` provisions a *machine*; `dev-setup.sh` provisions *this repo's tooling*. Key Principle 3 ("minimal dependencies") is now scoped to `install.sh`, since as written it was the exact sentence that would veto a dev-time dependency.
- `.claude-toolkit-ignore`: un-ignores `.claude/rules/workflow/backlog.md` so `claude-sync` pulls it. Its absence was the whole of the `backlog-notes-rule-missing` task, now removed from the backlog.

### Notes
- The boundary is the point; `dev-setup.sh` is just the thing that makes it concrete. The missing distinction had already produced one bad argument: bats-core was rejected for the test harness because "this repo bootstraps a bare machine, so its tests must run on a bare one" — wrong, since tests run on an already-provisioned dev machine. That constraint binds `install.sh` alone. This release does not exercise the freedom it restores: the plain-bash harness stays.
- The two scripts duplicate `try_sudo`, `pkg_install`, and their prompt rather than sharing a `lib/`. Deliberate — they are separate use cases and neither should break when the other changes, at a cost of ~25 duplicated lines. `install.sh` is untouched by this release, which is the test that the boundary holds.
- `pre-commit` installs via `uv tool install`, keeping the repo's no-system-Python stance, so `uv` is a hard dependency and `dev-setup` prompts for it when missing. `prompt_yn` assumes the default when stdin is not a TTY, so the script cannot hang unattended.
- `README.md` deliberately says nothing about any of this — it stays a machine-setup doc, and its "only `git` and `curl` up front" line remains correct for that audience. No `CONTRIBUTING.md`: one person works on this repo, so the principle lives in `CLAUDE.md` where future decisions actually read it.
- The apt path (`shellcheck` lowercase, vs `ShellCheck` on zypper) is unverified — no Ubuntu machine here. First Ubuntu run is the real test.

## [0.1.16] - 2026-07-29

### Changed
- `install.sh`: Nerd Fonts now fetches `releases/latest/download/` rather than the pinned `v3.2.1`, dropping the hand-maintained "check releases" comment that was the pin's only upkeep mechanism. The fonts are gated on an `fc-list` check, so machines with 3.2.1 already installed do not re-fetch — this affects fresh installs only.
- `CLAUDE.md`: added a **Tool Versions** section stating the default (track latest) and the three criteria that justify an exception, so each newly added tool no longer re-opens the question ad hoc.

### Notes
- Policy is *track latest; pin only for a stated reason, recorded inline as `# pinned: <reason>`*. The criteria: the artifact is content the configs reference by version (glyph codepoints, schemas, themes) rather than a self-updating program; an upstream release broke a real install here; or there is no self-update path and a known-bad release is in circulation. A version with no reason is not a pin.
- The distinction that made the policy tractable is *forced* versus *policy* pin. `curl | sh` installers cannot be pinned without vendoring the script, and `releases/latest/download/...` is fully under our control — so the question "pin or track" only genuinely applies to the fetches we own. nvm sits in a third category: its installer is tag-only upstream with no `latest` URL, so `v0.40.1` is forced rather than chosen, and now says so inline to survive the next version audit.
- Both pre-existing pins failed all three criteria on inspection. Nerd Fonts was simply the version current when fonts were added; nvm's was copied from upstream's README snippet, and is the weaker pin regardless since node itself installs via `nvm install --lts`. Net result is zero policy pins in the tree, which is why no `TOOL_VERSIONS` registry was introduced — a single forced version does not need one.

## [0.1.15] - 2026-07-28

### Added
- `tests/`: a runnable harness for the scripts that provision `$HOME`. 28 assertions across three suites, run by `make test`. Previously the target printed "Testing would go here (manual verification recommended)" and syntax-checked `install.sh` only — the v0.1.14 symlink refactor was verified by scratch-`HOME` scripts that were written ad hoc and thrown away.
  - `tests/test_links.sh` enforces what `links.sh` had only documented: no stray colon in any path (the `IFS=:` split truncates silently), every `src` exists, no duplicate `dest`, every `dest` under `$HOME`, and the nameref contract of `links_for_group`.
  - `tests/test_install.sh` asserts the produced link set equals `LINKS` exactly in both directions, every link resolves into the repo, and the repo's tracked `.gitconfig` is untouched by a run.
  - `tests/test_uninstall.sh` covers the four behaviors v0.1.14 introduced: total removal, a foreign link at a managed path skipped rather than deleted, a **dangling** link into the repo removed, and idempotence.
- `.pre-commit-config.yaml`: a shellcheck hook. It uses the system binary via `repo: local` rather than `koalaman/shellcheck-precommit`, which ships only a `docker_image` hook that cannot read the working tree under rootless Docker. Scoped to the executable scripts — shell *config* (`.bashrc`, `.aliases`) is sourced into an interactive shell rather than run, so SC2148 and SC1090 describe what those files are, not defects.

### Fixed
- `scripts/extract-claude-configs.sh`: `${file#$src_dir/}` left `$src_dir` unquoted inside the expansion, so it was treated as a glob pattern — a path containing `[`, `*`, or `?` would strip the wrong prefix. Surfaced by the new shellcheck hook (SC2295).

### Changed
- `Makefile`: `test` now syntax-checks all three scripts and runs every `tests/test_*.sh`, propagating a failing suite instead of swallowing it.
- `Makefile`, `uninstall.sh`: emoji removed from status output, matching `install.sh`, which never used any.

### Notes
- Test isolation rests on three mechanisms, each load-bearing. PATH stubs make the 15 `install_*` functions early-return on their `command -v` guard, so a run touches neither the network nor `sudo`. `GIT_CONFIG_GLOBAL` is required because `install.sh` runs `git config --global` and the real `~/.gitconfig` is a symlink into this repo — redirecting `HOME` alone is not enough, git follows the symlink and writes *through* it into the tracked file. Clearing `DISPLAY`/`WAYLAND_DISPLAY` forces headless, fixing the prompt count at 7 so the same input means the same thing on a GUI box and a headless one.
- The harness answers `install.sh`'s prompts positionally, and that stream cannot self-detect a mismatch: on EOF `read` returns non-zero but leaves `REPLY` empty, and `prompt_category` treats empty as *yes*. A prompt added to `install.sh` would have been answered yes silently while the suite still passed. `test_install.sh` now pins the accepted categories so that fails loudly instead.
- Backlog: added `dev-tooling-vs-bootstrap` (P3). `make lint` now hard-requires shellcheck, which `install.sh` does not install, so a fresh contributor hits "Executable shellcheck not found" on their first commit. Provisioning a new machine and developing this repo are different requirements and should be separated.

## [0.1.14] - 2026-07-28

### Fixed
- `uninstall.sh`: removed only 9 of the 13 symlinks `install.sh` created, leaving `~/.config/zellij/layouts/project.kdl`, `~/.config/broot/conf.hjson`, `~/.config/broot/launcher/bash/br`, and `~/.config/broot/launcher/installed-v4` dangling into a repo the user may then delete. `br` is sourced by `.bashrc`, so that one kept a removed tool wired into the shell rather than sitting inert. All 14 managed links are now removable.
- `uninstall.sh`: `DOTFILES_DIR` was hardcoded to `$HOME/dotfiles` — wrong for any checkout elsewhere. It was dead code before, but the new removal guard depends on it, so it now comes from `links.sh`. The closing message carried the same wrong path and now reports the real one.
- `install.sh`: `.duckdbrc` was verified under `INSTALL_RIPGREP` alone while being linked under `INSTALL_RIPGREP || INSTALL_BROOT`, so declining ripgrep but accepting broot linked the file and then reported it missing. Both now use the same condition.
- `install.sh`: `~/.config/broot/launcher/installed-v4` was linked but never verified — it had reached neither the verify list nor the uninstall list.

### Changed
- `links.sh` (new) is the single source of truth for every symlink. `install.sh` and `uninstall.sh` both source it and loop over `LINKS`; the three hand-maintained lists (link call-sites, verify call-sites, removal blocks) are gone. Adding a config to an existing group is now one line in one file. The three-list structure is what produced the gaps above — `installed-v4` had slipped out of two of them.
- `uninstall.sh`: removal is target-checked. A symlink at a managed path pointing outside the repo is the user's own, so it is skipped and reported rather than deleted. The guard tests the raw `readlink` target, not a resolved one, so a link dangling into a deleted repo is still cleaned up — that being the case this fix exists for. `rm` is never `-r`/`-f`: `~/.config/nvim` is a symlink to a directory.
- `uninstall.sh`: refuses to run as root, mirroring `install.sh`. Under `sudo`, `$HOME` is `/root`, every managed path misses, and the script would report success having removed nothing.

### Notes
- `links.sh` derives `DOTFILES_DIR` unconditionally rather than defaulting it, because that value decides what `uninstall.sh` may delete — an inherited environment variable must not be able to redirect it.
- Two constraints now documented in `links.sh`: no path may contain a `:` (callers split on it), and a caller's array must not be named `out` (bash rejects a self-referencing nameref). Neither is reachable today.
- Backlog: added `links-new-category-flow` (P3) and `install-script-testing` (P2), both split out of this work.

## [0.1.13] - 2026-07-28

### Added
- `install.sh`: `install_duckdb` joins the CLI extras group (prompt now reads "ripgrep, broot, bat, trash-cli, duckdb"). duckdb isn't packaged on zypper or apt, so the official installer is used unconditionally. It only symlinks into `~/.local/bin` when that directory already exists, so the function creates it first — without that, a fresh machine installs duckdb but never puts it on `PATH`.
- `.duckdbrc`, symlinked to `~/.duckdbrc`, applying to `duckdb -c` as well as the REPL: `.startup_text none` (no banner), `.maxrows 20`, `.thousand_sep ,`, `.nullvalue NULL` so a real NULL is distinguishable from an empty string, and `.timer on`. `.startup_text none` must be the literal first line — anything before it, comments included, triggers a "should be on top" warning on every run. Dot-commands take the rest of the line as their argument, so comments sit on their own lines rather than trailing.
- `docs/DUCKDB-REFERENCE.md`: `SUMMARIZE` as the opening move on an unfamiliar file, bare-path reads and globs for csv/tsv/ndjson/parquet, the `read_xlsx()` `header=false` default that yields columns named `A1`/`B1`, the Excel write path, and the `-no-init` escape hatch (there is no `-norc`).
- `uninstall.sh`: removes the `~/.duckdbrc` symlink.

### Fixed
- `Makefile`: `check-secrets` ran `pre-commit run detect-secrets`, but no such hook is configured — the target failed with "No hook with id 'detect-secrets'". It now runs `gitleaks`, which is what `.pre-commit-config.yaml` actually declares. `.PHONY` also gained the missing `install-hooks` and `backup` targets.

### Notes
- Excel writes need the `excel` extension, but `.duckdbrc` ships the `INSTALL excel; LOAD excel;` pair **commented out** — writing xlsx isn't a primary use, and loading it on every invocation isn't worth the cost. Both lines are needed if enabled: `autoinstall_known_extensions` fires on *autoload*, not on an explicit `LOAD`, so a bare `LOAD excel;` exits 1 on a machine that hasn't cached the extension — and a failed init line aborts the whole file, which would break every duckdb invocation rather than just the Excel ones.
- Backlog: added `uninstall-symlink-gaps` (P2) and `tool-version-pinning-policy` (P2), both surfaced by duckdb-setup research and deliberately kept out of its scope.

## [0.1.12] - 2026-07-28

### Added
- `.bashrc`: `AWS_VAULT_BACKEND=file`, so `aws-vault` stores credentials in its own encrypted file (`~/.awsvault/keys/`) instead of the KWallet-backed Secret Service default. KWallet's provider is global — pointing it at a project-specific wallet would make that wallet the catch-all for every app on the system, so the file backend is what actually gives per-use isolation. Without the export set, `aws-vault` silently falls back to KWallet and reports stored credentials as missing.

### Changed
- Backlog: `s3drive-eval` removed — S3Drive was evaluated and rejected (multi-file download is paywalled, and it wanted long-lived AWS credentials in a freemium client). The "S3/cloud storage GUI" slot it was filling resolved to "no GUI needed": `rclone mount --vfs-cache-mode full` exposes the bucket as a directory and `duckdb` reads parquet straight off it.
- Backlog: `new-machine-tools` widened from GUI/desktop tools to cover CLI tools as well, with the S3 outcome and install gotchas recorded (`aws-vault` isn't packaged for openSUSE; `rclone` remotes want `env_auth = true` so they read from `aws-vault` rather than storing their own copy).
- Backlog: added `duckdb-setup` (P1), `bitwarden-cli-setup` (P1), and `bitwarden-programmatic` (P2).

## [0.1.11] - 2026-07-28

### Added
- `.gitconfig`: multi-account routing by directory tree. `includeIf` stanzas point `~/projects/work/raiz/` and `~/projects/work/blumar/` at untracked identity files (`~/.gitconfig-raiz`, `~/.gitconfig-blumar`) carrying the per-account name, email, and `useConfigOnly = true`; each rewrites remotes to its own SSH host alias so the right key pushes. Personal repos rewrite `git@github.com:` to `git@github-hata:`. Auth and authorship are pinned separately because they fail independently.
- `docs/gitconfig-conditional-includes.md` rewritten from a generic `includeIf` note into the actual three-account setup: key generation and upload, the `~/.ssh/config` host aliases (`IdentitiesOnly yes` is load-bearing), identity files, per-account verification, and the gotchas — `includeIf` can't apply during `clone`, and repos outside the mapped trees fall back to the personal identity silently.

### Changed
- `.gitconfig`: credential helpers call `gh` from `PATH` instead of a hardcoded `/usr/bin/gh`, which broke on machines where gh installs elsewhere (homebrew, nix).

## [0.1.10] - 2026-07-28

### Added
- Neovim: treesitter-based folding for JSON and markdown. `zc`/`zo`/`za` collapse a JSON object/array from its key line or a markdown section from its heading (nested headings fold with it); clicking the `+`/`-` in the fold column toggles the same folds. Folds start open (`foldlevel=99`) and the `json` parser joins the ensure-installed list.

### Changed
- Neo-tree sidebar narrowed from 35 to 30 columns.

## [0.1.9] - 2026-07-27

### Fixed
- `.gitconfig`: `core.excludesfile` used a hardcoded `/home/hata/...` path, breaking on machines with a different username. Now `~/.gitignore_global`.

### Security
- `.gitconfig`: dropped `credential.helper = store`, which persists credentials in plaintext to `~/.git-credentials` and took precedence over `cache` for any host without a more specific block. GitHub and gist were already delegating to `gh auth git-credential` and were unaffected; other hosts (GitLab, self-hosted) now fall through to `cache` only.

## [0.1.8] - 2026-07-27

### Added
- Neovim: `nvim-treesitter-context` pins the current section heading (or code scope) at the top of the window while scrolling — up to 3 nested levels.
- Neovim: markdown-local `]]` / `[[` keymaps jump between ATX headings and anchor the heading to the true top line of the view, bypassing `scrolloff`.

## [0.1.7] - 2026-07-23

### Added
- `trash-cli` added to the CLI-extras install category. Packaged under the same name on both openSUSE and Debian/Ubuntu; provides the `trash` command and is included in the install verify loop.

## [0.1.6] - 2026-07-23

### Added
- broot file navigator wired in: the `br` shell function (sourced by `.bashrc`) so quitting can `cd` your shell, a committed `conf.hjson` with custom verbs (`Ctrl-e` edit in nvim, `Ctrl-g` lazygit, `Ctrl-v` bat preview) and git-status-by-default, and an `installed-v4` marker so broot never prompts to self-install. All symlinked by `install.sh`. See `docs/BROOT-REFERENCE.md`.
- `bat` added to the CLI-extras install category (with a `batcat`→`bat` shim for Debian/Ubuntu, where the package ships under the other name).
- Neovim telescope pickers beyond find-files/live-grep: buffers, help tags, resume, recent files, keymaps, document symbols, diagnostics, and LSP references (`gr`). All grouped under the `<leader>f` "find" prefix.
- `docs/NVIM-REFERENCE.md` and `docs/ZELLIJ-REFERENCE.md` — keybind/usage refreshers, linked from the README's Editor and Multiplexer entries.

### Fixed
- Neo-tree no longer fills the screen when the last buffer closes (`close_if_last_window`), and `<leader>bd` now deletes the buffer without closing its window/split — the sidebar layout stays intact.
- Telescope now tracks `master` instead of the pinned `0.1.8` tag, which called the removed `ft_to_lang` and crashed the previewer on the current nvim/treesitter `main` branch.

### Changed
- Telescope find-files rebound from `Ctrl-p` to `<leader>ff` (zellij owns `Ctrl-p` for pane mode).

### Notes
- Backlog: renamed `nvim-lazygit` → "Install lazygit + wire into nvim and broot" (P2). broot's `Ctrl-g` verb already calls lazygit; the task now covers the shared `install_lazygit` prereq for both consumers.
- Backlog: added `telescope-fzf-native` (P3) — consider the C-compiled sorter for faster fuzzy filtering.
- Scope cleanup per `docs/agent/identity.md`: removed out-of-scope files that don't help a fresh machine reach working state — `dotfiles-setup-guide.md` (stray root doc), `docs/analysis`/`docs/plans`/`docs/sessions` (session and planning history), and `templates/pre-commit-config-python.yaml` (belongs in `python-template`). Fixed the dangling `dotfiles-setup-guide.md` link in `docs/BOOTSTRAP.md`, dropped the now-moot `.gitignore` entries, and refreshed the out-of-scope examples in `identity.md`.

## [0.1.5] - 2026-07-23

### Added
- `install.sh` now installs the tool roster, not just symlinks configs. Distro detection (zypper on Tumbleweed, apt on Ubuntu/WSL) drives install-if-missing per category: core CLI (starship, zellij, neovim, zoxide, ripgrep, broot), GUI (ghostty, Nerd Fonts), runtimes (uv, node, docker), and optionally Claude Code (+ playwright chromium). Already-installed tools skip straight to linking (idempotent). A root-guard refuses `sudo ./install.sh` so user-space installs land in `$HOME`; `sudo` is invoked inline only where root is needed, and a failure is recorded and reported rather than aborting the run. rust/go stay doc-only.

### Fixed
- `alias cd='z'` is now guarded behind `command -v zoxide` — without zoxide installed, `cd` no longer breaks on a fresh machine.
- Go env in `.bashrc` (`GOROOT`/`GOPATH`/PATH) guarded behind `/usr/local/go` existence.

### Changed
- Docs realigned with the installed roster: identity's clone-and-run trait names the tiers and the settled roster (stale "Open Tasks" removed); `docs/BOOTSTRAP.md` retitled as Ubuntu/WSL pre-steps and no longer claims install.sh "only symlinks configs"; `docs/DUAL-BOOT-TUMBLEWEED.md` Phase 4 trimmed to prerequisites + `./install.sh`; README documents the roster tiers and install-if-missing behavior.

### Notes
- Bootstrap docs now install `ripgrep`: added to the `apt` base-packages line in `docs/BOOTSTRAP.md` (WSL/Ubuntu) and the `zypper in` dev-tools line in `docs/DUAL-BOOT-TUMBLEWEED.md` (openSUSE, plus `ripgrep-bash-completion`). It was an undocumented dependency — the repo's bash guard enforces `rg` over `grep -r` and nvim's telescope live-grep needs it.

## [0.1.4] - 2026-07-23

### Added
- Buffer tabs in nvim (VS Code style) via `bufferline.nvim` with catppuccin/Monokai highlights: `Tab`/`Shift+Tab` cycle buffers, `Ctrl+1`..`Ctrl+9` jump by position, `<leader>bd` closes and `<leader>bp` pins. The catppuccin highlight lookup is guarded with `pcall` so config survives load-order shifts, and neo-tree gets an offset so tabs don't overlap the sidebar.

### Changed
- neo-tree sidebar toggle moved from `Ctrl+e`/`Ctrl+n` to `<leader>e`, freeing `Ctrl+e` (zellij move) and `Ctrl+n` (zellij resize) from collision. `Alt+e` was considered but rejected — Alt-as-modifier is unreliable across terminals.

## [0.1.3] - 2026-07-23

### Fixed
- `proj` never created a new session — `zellij --layout X --session NAME` errors "session not found" when NAME doesn't exist instead of creating it. Now uses `zellij --layout project attach "$name" -c` (create-or-attach). Pre-existing bug from 0.1.1, exposed while testing the create path.

### Added
- Floating "scratch" terminal in the project layout — a quick shell toggled with `Alt+f` over the nvim+Claude panes, persists across toggles
- `projtab` shell function: opens the current repo as a project *tab* in the running zellij session (focus-if-exists), and defers to `proj` when outside zellij — giving a two-scope model (`proj` = session per project, `projtab` = tab in the current session)
- Project launch opens `BACKLOG.md` with the neo-tree sidebar when the repo has one, else opens the directory (shared by `proj` and `projtab`)
- `Alt+1`..`Alt+9` jump directly to tabs without entering tab mode
- `scripts/check-keybind-collisions.py`: reports chords bound in both ghostty and zellij (normalizes modifier spelling), separating global from mode-local collisions

### Changed
- zellij mode entry aligned to the `Ctrl+*` convention: lock on `Ctrl+g` (symmetric with the `Ctrl+g` that exits lock), move on `Ctrl+e` — reverses the `Alt+m` move binding from 0.1.2
- Project layout panes named (`nvim`, `claude-code`, `scratch`) and `pane_frames` re-enabled so the focused pane and names are visible — reverses the `pane_frames` disable from 0.1.2
- Project layout restructured with a `default_tab_template` so tabs created via `new-tab` keep their tab-bar/status-bar (without it, `projtab` tabs rendered bare)

### Notes
- Keybind policy recorded: zellij (and what runs inside it) owns keybinds; ghostty stays out of the way, and on friction the ghostty binding is removed (`shift+enter` kept). Backlog `keybind-mnemonics` (P2) added to later normalize the *meaning* of mnemonic letters across tools
- Known: `projtab` has occasionally duplicated a tab instead of focusing the existing one; cause not pinned down, left as-is (a stray tab is cheap to close)

## [0.1.2] - 2026-07-23

### Fixed
- lualine theme set to `catppuccin-mocha` (the bare `catppuccin` theme does not exist, only flavor-specific ones) and declares catppuccin as a dependency so load order is correct
- treesitter migrated to the `main` branch for Neovim 0.12 compatibility — the pinned `v0.9.2` tag threw `attempt to call method 'range'` on 0.12; highlight/indent now enabled via a `FileType` autocmd

### Changed
- Dropped the `sqls` SQL LSP from `mason-lspconfig` and lsp-config (it requires a Go toolchain, which isn't installed, so Mason failed to build it)
- treesitter manages `bash` in addition to `lua`/`python`/`markdown`; removed the orphan `diff` parser that broke `:TSUpdate`
- neo-tree sidebar toggle bound to `Ctrl+e` with width 35
- zellij move-mode moved off `Ctrl+h` to `Alt+m` so `Ctrl+h/j/k/l` reach Neovim splits; `pane_frames` disabled

### Removed
- Stale `.claude-sync-ignore` (referenced a non-existent `skills/wrap-up/` path)

### Notes
- Added `docs/BOOTSTRAP.md` §6 keyboard-layout guidance: use `us(altgr-intl)` on native desktops so `'`/`"` type instantly (no dead keys) while Spanish accents stay on AltGr; `setxkbmap` test + `localectl` persist commands

## [0.1.1] - 2026-07-22

### Added
- Neovim buildout: nvim-cmp + LuaSnip completion, gitsigns, nvim-autopairs, which-key, undotree, LSP format-on-save, and `autoread` + `checktime` so Claude Code's edits in the adjacent pane reload live
- Per-project workflow: `.config/zellij/layouts/project.kdl` (nvim 2/3, Claude Code 1/3) and a `proj` shell function that creates or attaches a zellij session named after the current directory
- `EDITOR`/`VISUAL=nvim` and a guarded uv env source in `.bashrc`; uv added to the README tool table

### Changed
- Ghostty `window-theme=ghostty` so window chrome follows the dark terminal background
- `mason-lspconfig` `ensure_installed` now matches the enabled LSPs (added basedpyright, ruff, sqls)

### Removed
- VS Code entirely: install/uninstall prompts, symlink logic, and `.config/Code/` — Neovim is now the sole editor
- Stale root doc `20260107_neovim_status.md` (its recommendations are now implemented)

### Notes
- Added `docs/BOOTSTRAP.md`: fresh-machine pre-steps (WSL setup, base packages, GitHub auth, tool installs incl. Docker+Compose, Claude Code, Playwright chromium, WSL font caveat); linked from README prerequisites
- Added `docs/DUAL-BOOT-TUMBLEWEED.md`: dual-boot guide for this PC (disk facts, cleanup phase, install walkthrough, NVIDIA/MOK, snapper escape hatches, Fedora fallback); shrink moved to installer-side after Disk Management hit NTFS-metadata cap
- Backlog: distro decision recorded (Tumbleweed first, Fedora fallback; Debian testing / Arch ruled out); disk-cleanup task completed and removed (C: 15→127 GB free via docker prune + vhdx compaction + fstrim)
- Added project identity doc (`docs/agent/identity.md`): bootstrap kit for fresh Linux/WSL machines — clone-and-run, symlinks, idempotent; scope boundaries and decision filter
- Migrated backlog to `BACKLOG.json` (claude-toolkit managed); `BACKLOG.md` is now auto-rendered and gitignored
- Backlog seeded with identity-driven tasks: settle tool roster, implement tool installation in `install.sh`, cut out-of-scope files

## [0.1.0] - 2026-07-22

Initial versioned release. Capabilities to date:

### Added
- `install.sh` interactive installer with headless detection, category prompts (Starship, Neovim, Zellij, Ghostty, VS Code, Fonts), and symlink verification
- Shell config (bash, aliases, functions), git config, Starship prompt, Ghostty, Zellij, Neovim, VS Code settings
- `.claude-toolkit-ignore` declaring toolkit-synced rules not applicable to this repo

### Changed
- `.claude/` is now managed by claude-toolkit sync; repo tracks only `settings.json` and `mcp.json` (removed locally-maintained hooks/skills superseded by the toolkit)
- Removed non-applicable synced rules (python-conventions, backlog, lessons-policy, env-vars, permissions-config, settings-reload, execution, claude-md-standard, artifacts-gitignored)
- Zellij config overhaul; simplified `zja` alias; dropped `claude-sync` alias
- Restructured `BACKLOG.md` to priority-based format
