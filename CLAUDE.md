# Project Context

This is a NixOS and Home Manager configuration repository supporting multiple platforms (NixOS, WSL2).

## Language

- All code comments, commit messages, and documentation must be written in English
- Conversations with Claude may be in Japanese, but any files committed to the repository must use English

## Repository Structure

Hosts are built with [den](https://den.denful.dev) (migration in progress):

- `den/` - Every file is a flake-parts module loaded with import-tree; paths containing `/_` are skipped
  - `den.nix` - den setup
  - `legacy-hosts.nix` - Declares the hosts and their roles; still builds each host's base from `hosts/`, `home/` and `system/`
  - `roles/` - Role aspects that list the features a kind of host gets (base, workstation, gaming)
  - `features/<category>/<feature>/` - One aspect per feature (`<feature>.nix`), with its NixOS and Home Manager modules in `_nixos/` and `_homeManager/`
- `hosts/` - Host-specific configurations (desktop, wsl, macbook)
- `home/` - Per-platform Home Manager base settings (common, nixos, wsl)
- `system/` - Per-platform NixOS base settings (common, nixos, wsl)
- `lib/` - Custom Nix library functions
- `pkgs/` - Custom packages
- `overlays/` - Nixpkgs overlays
- `data/` - Per-user/platform data (username, homeDirectory, git config)

## Feature Classification

Features (`den/features/<category>/`) are categorized by **purpose**, not by implementation:

- **shell**: Would you use it without a development project? (bat, fzf, fish, zellij)
- **dev**: Requires a development project context (git, neovim, claude-code)
- **apps**: GUI applications launched by the user (firefox, steam, 1password)
- **desktop**: Desktop environment infrastructure (window manager, input method, theme)
- **lang**: Programming language toolchains

## Platform System

- Automatic imports are done with `localLib.importModules ./. { host; platforms?; }`, which collects `*.nix` files and subdirectories containing a `default.nix`
- Roles decide which features a host gets: every host includes `base`; nixos platform hosts also include `workstation` and `gaming` (`den/legacy-hosts.nix`)
- A new feature is an aspect `den.aspects.<feature>` listed in a role's `includes`; it may set `nixos`, `homeManager`, or both
- A standalone setting for one platform only goes in that platform's directory (e.g. `home/wsl/wl-clipboard.nix`)
- Within a feature used by several platforms, every auto-importing `default.nix` forwards `host`, so subdirectories named after a known platform (`nixos`, `wsl`) are imported only when they match `host.platform`; shared config goes in a `common/` subdirectory
- Hosts built outside this repository (e.g. the work host) use the exported `lib.mkNixosHost` and layer their own modules on top; keep this repository free of work-specific conditionals

## Nix Conventions

### Module Structure

- For a `default.nix` that only auto-imports its directory, use `{ localLib, host, ... }: localLib.importModules ./. { inherit host; }`
- Separate concerns into individual `.nix` files (e.g., `environment.nix`, `keybindings.nix`)
- For config files, create a `config/` or `settings/` subdirectory

### Config File Management

- Place raw config files (JSON, KDL, etc.) alongside `default.nix`
- Use `localLib.concatConfig` for concatenating multiple config fragments
- Use `xdg.configFile` for XDG-compliant applications
- Use `home.file` for files that must be in `$HOME`

### Function Arguments

- Use `_:` when no arguments are needed (linter preference)
- Destructure only the arguments you need: `{ pkgs, lib, ... }:`

### Building and Checking

- Flakes ignore untracked files: `git add -N <new files>` before `nix build` or switching
- Check a host's Home Manager output without switching: build `.#nixosConfigurations.<host>.config.home-manager.users.<user>.home.activationPackage` and inspect `home-files/`
- Flake `inputs` must be literal: no `let` bindings or string interpolation in URLs
- Never bump `stateVersion` when moving to a new NixOS release

### WSL

- Windows executables go in `programs.wslexe` (`home/wsl/wslexe/default.nix`): `onWindowsFs` (Windows exe under `/mnt/[a-z]/`), `always`, and per-command `options`; never hard-code Windows paths
- Claude Code settings are Nix attrsets (`den/features/dev/claude-code/_homeManager/settings/`); lists such as `permissions.allow` merge across modules and downstream flakes
