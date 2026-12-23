{
  description = "drop-stones' nix configuration for NixOS/WSL2";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Flake framework: module system for flake outputs
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # den: aspect-oriented host configurations (den/). 0.x: minor releases
    # can break, so pin a tag and read the release notes before bumping.
    den.url = "github:denful/den/v0.21.0";

    # Loads every module under a directory (used for den/)
    import-tree.url = "github:denful/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs"; # same version with inputs.nixpkgs
    };

    # WSL2
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Hardware quirks (Apple T2 for the macbook host)
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative disk prtitioning
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # DMS (Dux Modular Shell, formerly DankMaterialShell): desktop shell
    # for wayland compositors.
    # Pinned to a release series; bump together with `dms-greeter` below
    # (dux-greeter has no `stable` branch).
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable-2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # DMS greeter, split out of the shell in 2.1.
    # Pinned to the same release series as `dms` above.
    dms-greeter = {
      url = "github:duxlabs-dev/dux-greeter/stable-2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # fcitx5-hazkey packaged for NixOS
    nix-hazkey = {
      url = "github:aster-void/nix-hazkey";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # Declarative Flatpak package management via home-manager
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak/?ref=latest";
    };

    # pre-commit hooks (nixfmt/statix/deadnix) installed via `nix develop`
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # wallpapers
    wallpapers = {
      url = "git+ssh://git@github.com/drop-stones/wallpapers";
      flake = false;
    };

    # nvim-config
    nvim-config = {
      url = "github:drop-stones/nvim-config";
      flake = false;
    };

    # Claude Code plugins and skills
    claude-plugins-official = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };

    # fish plugins
    betterescape-fish = {
      url = "github:drop-stones/betterescape.fish";
      flake = false;
    };
    initcache-fish = {
      url = "github:drop-stones/initcache.fish";
      flake = false;
    };
    wslwrap-fish = {
      url = "github:drop-stones/wslwrap.fish";
      flake = false;
    };

    # zellij plugins: latest release wasm, loaded from the store. zellij never
    # re-downloads a cached plugin URL, so `nix flake update` is the update path.
    zellij-hud-wasm = {
      url = "file+https://github.com/drop-stones/zellij-hud/releases/latest/download/zellij-hud.wasm";
      flake = false;
    };
    zellij-loom-wasm = {
      url = "file+https://github.com/drop-stones/zellij-loom/releases/latest/download/zellij-loom.wasm";
      flake = false;
    };
    im-switch-wasm = {
      url = "file+https://github.com/drop-stones/im-switch.zellij/releases/latest/download/im-switch.wasm";
      flake = false;
    };
    zellij-dispatch-wasm = {
      url = "file+https://github.com/drop-stones/zellij-dispatch/releases/latest/download/zellij-dispatch.wasm";
      flake = false;
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      let
        localLib = import ./lib (
          inputs
          // {
            inherit (inputs.nixpkgs) lib;
            root = inputs.self.outPath;
          }
        );
        args = inputs // {
          inherit localLib;
        };
      in
      {
        imports = [
          inputs.git-hooks.flakeModule
          (inputs.import-tree ./den)
        ];

        # Lets den/ modules use the custom lib during the den migration
        _module.args.localLib = localLib;

        systems = [ "x86_64-linux" ];

        flake = {
          # Custom Nix library (e.g. mkNixosHost), exported for downstream flakes
          # that build hosts on top of this configuration.
          lib = localLib;

          nixosConfigurations = {
            desktop = import ./hosts/desktop args;
            wsl = import ./hosts/wsl args;
            # macbook: built by den (den/hosts/macbook.nix)
          };
        };

        perSystem =
          { config, pkgs, ... }:
          {
            # Format + lint Nix on every commit. `nix develop` once per machine
            # installs the git pre-commit hook; `nix flake check` runs the same checks.
            pre-commit.settings.hooks = {
              nixfmt.enable = true;
              statix.enable = true;
              deadnix.enable = true;
            };

            # `nix fmt`: format every Nix file in the repository with nixfmt
            formatter = pkgs.nixfmt-tree;

            devShells.default = pkgs.mkShell {
              shellHook = config.pre-commit.installationScript;
              buildInputs = config.pre-commit.settings.enabledPackages;
            };
          };
      }
    );
}
