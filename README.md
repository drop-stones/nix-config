# nix-config

NixOS and Home Manager configuration for multiple platforms.

## Supported Platforms

| Host | Platform | Architecture | Description |
|------|----------|-------------|-------------|
| [`desktop`](modules/hosts/desktop/) | NixOS | x86_64-linux | Standalone NixOS desktop |
| [`wsl`](modules/hosts/wsl/) | NixOS on WSL2 | x86_64-linux | WSL2 personal environment |
| [`macbook`](modules/hosts/macbook/) | NixOS | x86_64-linux | MacBook Pro 13" 2020 (Intel, T2) |

## Repository Structure

```
.
├── modules/           # every module (flake-parts modules, den aspects)
│   ├── hosts/         # One aspect per host, with its install guide
│   ├── users/         # The user (account, git identity)
│   ├── roles/         # base, bare-metal, workstation, gaming
│   └── features/
│       ├── shell/     # Shell and terminal tools (fish, zellij, bat, fzf, ...)
│       ├── dev/       # Development tools (git, neovim, claude-code, ...)
│       ├── apps/      # GUI applications (firefox, alacritty, 1password, ...)
│       ├── desktop/   # Desktop environment (niri, dms, fonts, fcitx5, ...)
│       ├── lang/      # Language toolchains (nix, rust, python, nodejs, ...)
│       ├── system/    # OS base (boot, disk layout, locale, Nix settings)
│       └── hardware/  # Device support (bluetooth, firmware)
└── home/wsl/wslexe/   # Transitional: wslexe settings for the wsl host
```

## Installation

See the README in each host directory:

- [Desktop installation](modules/hosts/desktop/README.md)
- [MacBook installation](modules/hosts/macbook/README.md)
- [WSL2 installation](modules/hosts/wsl/README.md)

After the first boot, clone the repository with ghq:

```bash
ghq get drop-stones/nix-config
```

`nh` expects the local checkout at `~/ghq/github.com/drop-stones/nix-config` (see [modules/features/dev/nh/nh.nix](modules/features/dev/nh/nh.nix)).
