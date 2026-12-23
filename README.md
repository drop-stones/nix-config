# nix-config

NixOS and Home Manager configuration for multiple platforms.

## Supported Platforms

| Host | Platform | Architecture | Description |
|------|----------|-------------|-------------|
| [`nixos`](hosts/nixos/) | NixOS | x86_64-linux | Standalone NixOS desktop |
| [`nixos-wsl`](hosts/wsl/) | NixOS on WSL2 | x86_64-linux | WSL2 personal environment |
| [`macbook`](hosts/macbook/) | NixOS | x86_64-linux | MacBook Pro 13" 2020 (Intel, T2) |
| [`darwin`](hosts/darwin/) | macOS (nix-darwin) | x86_64-darwin | Intel Mac |

## Repository Structure

```
.
├── hosts/           # Host-specific configurations
├── home/            # Per-platform Home Manager base settings (common, nixos, darwin, wsl)
├── system/          # Per-platform NixOS/darwin base settings (common, nixos, darwin, wsl)
├── modules/         # Reusable module library
│   ├── home/
│   │   ├── shell/   # Shell and terminal tools (fish, zellij, bat, fzf, ...)
│   │   ├── dev/     # Development tools (git, neovim, claude-code, ...)
│   │   ├── apps/    # GUI applications (firefox, alacritty, 1password, ...)
│   │   ├── desktop/ # Desktop environment (niri, fonts, theme, fcitx5, ...)
│   │   └── lang/    # Language toolchains (nix, rust, python, nodejs, ...)
│   └── system/      # NixOS/darwin system modules (apps, desktop, dev)
├── lib/             # Custom Nix library functions
├── pkgs/            # Custom packages
├── overlays/        # Nixpkgs overlays
└── data/            # Per-user/platform data (username, homeDirectory, ...)
```

## Installation

See the README in each host directory:

- [NixOS installation](hosts/nixos/README.md)
- [macOS (darwin) installation](hosts/darwin/README.md)
- [MacBook installation](hosts/macbook/README.md)
- [WSL2 installation](hosts/wsl/README.md)

After the first boot, clone the repository with ghq:

```bash
ghq get drop-stones/nix-config
```

`nh` expects the local checkout at `~/ghq/github.com/drop-stones/nix-config` (see [modules/system/dev/nh/nh.nix](modules/system/dev/nh/nh.nix)).

## Downstream Flakes

The custom library is exported as `lib`, so another flake can build a host on
top of this configuration with `lib.mkNixosHost` and add its own modules (the
work host is maintained this way in a separate repository).
