# Project Context

This is a NixOS and Home Manager configuration repository supporting multiple platforms (NixOS, WSL2).

## Language

- All code comments, commit messages, and documentation must be written in English
- Conversations with Claude may be in Japanese, but any files committed to the repository must use English

## Repository Structure

Hosts are built with [den](https://den.denful.dev), following the dendritic pattern:

- `modules/` - Every file is a flake-parts module loaded with import-tree; paths containing `/_` are skipped
  - `den.nix` - den setup (batteries for every host and user)
  - `nixpkgs.nix` - Package sets for every host (unfree, `pkgs.unstable`, Home Manager using the host's pkgs)
  - `hosts/<host>/` - One aspect per host (`<host>.nix`: den host declaration, roles, hardware), plus its install guide
  - `users/` - The user (`den.users` entry and aspect: account, git identity)
  - `roles/` - Role aspects that list the features a kind of host gets (base, bare-metal, workstation, gaming)
  - `features/<category>/<feature>/` - One aspect per feature (`<feature>.nix`)
- `home/wsl/wslexe/` - Transitional: the wslexe Home Manager settings, imported by the wsl host until the wslexe flake input lands

## Feature Classification

Features (`modules/features/<category>/`) are categorized by **purpose**, not by implementation:

- **shell**: Would you use it without a development project? (bat, fzf, fish, zellij)
- **dev**: Requires a development project context (git, neovim, claude-code)
- **apps**: GUI applications launched by the user (firefox, steam, 1password)
- **desktop**: Desktop environment infrastructure (window manager, input method, theme)
- **lang**: Programming language toolchains
- **system**: OS base (boot, disk layout, locale, Nix settings)
- **hardware**: Device support (bluetooth, firmware)

## Aspects

- A feature is an aspect `den.aspects.<feature>` listed in a role's `includes`; it may set `nixos`, `homeManager`, `user` (forwarded to `users.users.<name>`), or several
- A small feature lives in its `<feature>.nix`; a larger one keeps its modules in `_nixos/` and `_homeManager/`, which the aspect imports with `inputs.import-tree`
- A module that needs a flake input is a top-level module of the feature directory that adds to the aspect (`{ inputs, ... }: { den.aspects.<feature>.homeManager = ...; }`); lower-level modules get no specialArgs
- Read context from den, not from module arguments: `host` (e.g. `host.wsl.enable`) and `user` (e.g. `user.userName`) in an aspect function or class module
- WSL-only parts of a feature go in `_wsl/`, imported when `host.wsl.enable`
- Packages not in nixpkgs live next to the feature that uses them (e.g. fish's `_pkgs/`), added by its overlay
- Every `.nix` outside a `/_` directory is a flake-parts module: plain NixOS/Home Manager modules and package files go under `_nixos/`, `_homeManager/`, `_wsl/` or `_pkgs/`
- den drops content silently: `homeManager` on host-included aspects reaches users only through `den.batteries.host-aspects` (`modules/den.nix`), and an unknown aspect key becomes a class nobody reads
- A new host is `modules/hosts/<name>/<name>.nix` declaring `den.hosts.x86_64-linux.<name>`; its name is its hostName, which `nh os switch` matches

## Nix Conventions

### Module Structure

- Separate concerns into individual `.nix` files (e.g., `environment.nix`, `keybindings.nix`)
- For config files, create a `config/` or `settings/` subdirectory

### Config File Management

- Place raw config files (JSON, KDL, etc.) alongside `default.nix`
- Concatenate config fragments with `lib.filesystem.listFilesRecursive` and `lib.concatMapStringsSep`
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
- Verify behaviour-preserving refactors by comparing `nix eval --raw .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath` before and after; if only ordering changed it, compare sorted sets (packages, units, config files) or use `nix run nixpkgs#nix-diff`
- Module import order is not stable across refactors: pin order-sensitive merges (e.g. `programs.fish.interactiveShellInit`) with `lib.mkOrder` instead of relying on file order
- Format with `nix fmt`; a nixfmt from another nixpkgs can format differently from the pre-commit hook

### WSL

- Windows executables go in `programs.wslexe` (`home/wsl/wslexe/default.nix`, for now): `onWindowsFs` (Windows exe under `/mnt/[a-z]/`), `always`, and per-command `options`; never hard-code Windows paths
- Claude Code settings are Nix attrsets (`modules/features/dev/claude-code/_homeManager/settings/`); lists such as `permissions.allow` merge across modules
