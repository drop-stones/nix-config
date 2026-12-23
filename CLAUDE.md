# Project Context

This is a NixOS and Home Manager configuration repository supporting multiple platforms (NixOS, WSL2).

## Language

- All code comments, commit messages, and documentation must be written in English
- Conversations with Claude may be in Japanese, but any files committed to the repository must use English

## Repository Structure

The repository is organized into three conceptual layers:

1. **host** — individual machine configurations (`hosts/`)
2. **platform** — per-platform base settings and module enablement (`home/`, `system/`)
3. **module** — reusable module library, basically platform-agnostic (`modules/`)

- `den/` - [den](https://den.denful.dev) host declarations and aspects; every file is a flake-parts module loaded with import-tree (migration in progress: `legacy-hosts.nix` builds each host from the module tree below)
- `hosts/` - Host-specific configurations (desktop, wsl, macbook)
- `home/` - Per-platform Home Manager base settings and module enablement (common, nixos, wsl)
- `system/` - Per-platform NixOS base settings and module enablement (common, nixos, wsl)
- `modules/` - Reusable module library
  - `home/shell/` - Shell environment and terminal tools (fish, zellij, bat, fzf, etc.)
  - `home/dev/` - Development tools (git, neovim, claude-code, ssh, etc.)
  - `home/apps/` - GUI applications (firefox, alacritty, steam, 1password)
  - `home/desktop/` - Desktop environment (DMS, niri, fonts, theme, fcitx5, etc.)
  - `home/lang/` - Language toolchains (nix, rust, python, nodejs, etc.)
  - `system/` - NixOS system modules (apps, desktop, dev, hardware)
- `lib/` - Custom Nix library functions
- `pkgs/` - Custom packages
- `overlays/` - Nixpkgs overlays
- `data/` - Per-user/platform data (username, homeDirectory, git config)

## Module Classification

Modules are categorized by **purpose**, not by implementation:

- **shell**: Would you use it without a development project? (bat, fzf, fish, zellij)
- **dev**: Requires a development project context (git, neovim, claude-code)
- **apps**: GUI applications launched by the user (firefox, steam, 1password)
- **desktop**: Desktop environment infrastructure (window manager, input method, theme)
- **lang**: Programming language toolchains

## Platform System

- Automatic imports are done with `localLib.importModules ./. { host; platforms?; }`, which collects `*.nix` files and subdirectories containing a `default.nix`
- Each platform picks whole module categories in `home/<platform>/modules.nix` and `system/<platform>/modules.nix` (e.g. wsl skips `apps` and `desktop`)
- A standalone setting for one platform only goes in that platform's directory (e.g. `home/wsl/wl-clipboard.nix`)
- Within a category used by several platforms, every auto-importing `default.nix` (category-level ones included) forwards `host`, so subdirectories named after a known platform (`nixos`, `wsl`) are imported only when they match `host.platform`; shared config goes in a `common/` subdirectory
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
- Claude Code settings are Nix attrsets (`modules/home/dev/claude-code/settings/`); lists such as `permissions.allow` merge across modules and downstream flakes
