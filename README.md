# Dotfiles

Personal development environment configuration for shell, git, editors, and terminal.

## Quick Setup

```bash
git clone https://github.com/yourusername/dotfiles.git
cd dotfiles
./install.sh
```

## Prerequisites

> **Fresh machine?** See [docs/BOOTSTRAP.md](docs/BOOTSTRAP.md) for the full
> path from a blank Windows/WSL install to running `install.sh`.

Only `git` and `curl` are required up front — `install.sh` installs the rest.

## What install.sh Installs

Each category prompt means install-if-missing (native package on Tumbleweed,
curl installer/tarball on Ubuntu) plus config symlinks. Already-installed
tools skip straight to linking. Run as your user — the script invokes `sudo`
inline where root is needed.

| Tier | Tools |
|------|-------|
| Core (prompt, default Y) | starship, zellij, neovim, zoxide (with fzf), ripgrep, broot, bat, duckdb |
| Core GUI | ghostty, Nerd Fonts (JetBrainsMono + FiraCode) |
| Runtimes (prompt, default Y) | uv, node, docker |
| Optional (prompt, default Y) | Claude Code (+ playwright chromium) |
| System (prompt, default Y) | earlyoom (kills runaway processes, preferring Python, before a freeze) |
| System (prompt, default N) | swap: zram (zram-generator, ram/2) + 8G btrfs swapfile via `scripts/swap-setup.sh` |
| Desktop (prompt, default N) | KDE settings: dark theme, us/altgr-intl keyboard; WirePlumber camera fix |
| Doc-only (see [BOOTSTRAP.md](docs/BOOTSTRAP.md)) | rust, go |

## What's Included

- **Shell**: Bash configuration, aliases, functions
- **Git**: Global config, ignore patterns
- **Prompt**: Starship configuration
- **Terminal**: Ghostty settings
- **Multiplexer**: Zellij layouts and config — [keybind reference](docs/ZELLIJ-REFERENCE.md)
- **Editor**: Neovim (lazy.nvim, LSP, completion, in-buffer markdown rendering) — [keybind reference](docs/NVIM-REFERENCE.md)
- **File navigator**: broot (`br` cd's your shell) — [reference](docs/BROOT-REFERENCE.md)
- **Data CLI**: duckdb (csv/json/parquet/xlsx from the shell) — [reference](docs/DUCKDB-REFERENCE.md)
- **Desktop (KDE)**: dark theme + keyboard layout via `scripts/kde-setup.sh` — [setup](docs/BOOTSTRAP.md)
- **Memory**: earlyoom with a dotfiles override (`etc/systemd/system/earlyoom.service.d/`, copied to `/etc`)
- **Swap**: zram first tier + btrfs swapfile in a `/var/swap` subvolume via `scripts/swap-setup.sh` (re-run after a snapper rollback)
- **Audio/video**: WirePlumber drop-in disabling the libcamera monitor (fixes browser calls losing A/V); `audiofix` alias restarts the PipeWire stack

## Related Projects

| Project | Description |
|---------|-------------|
| [claude-toolkit](https://github.com/yourusername/claude-toolkit) | Claude Code skills, agents, hooks, and memory templates |
| [python-template](https://github.com/yourusername/python-template) | Python/data engineering project scaffold |

## Structure

```
dotfiles/
├── .bashrc, .aliases     # Shell config
├── .gitconfig, etc.      # Git config
├── .config/
│   ├── starship.toml     # Prompt
│   ├── ghostty/          # Terminal
│   ├── zellij/           # Multiplexer
│   └── nvim/             # Editor
├── links.sh              # Symlink list (shared by install/uninstall)
├── install.sh            # Installation script
└── uninstall.sh          # Removes the symlinks
```

## Installation

The `install.sh` script installs missing tools and symlinks configuration files to their expected locations. Which files get symlinked is defined in `links.sh`, which `uninstall.sh` reads too, so every link is removable. Run it after cloning:

```bash
./install.sh
```

To update after pulling changes:

```bash
./install.sh
```

## Troubleshooting

**Fonts not rendering correctly**
- Ensure Nerd Fonts installed: `fc-list | grep -i nerd`
- Configure your terminal to use "JetBrainsMono Nerd Font"

**Starship prompt not showing**
- Check if installed: `starship --version`
- Verify .bashrc sources correctly: `source ~/.bashrc`

**Zellij keybinds not working**
- Check config loaded: `zellij options`
- Config path: `~/.config/zellij/config.kdl`

## License

MIT
