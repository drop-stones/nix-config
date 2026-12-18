{
  description = "drop-stones' nix configuration for NixOS/macOS/WSL2";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs"; # same version with inputs.nixpkgs
    };

    # WSL2
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Darwin
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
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

    # secrets management
    agenix = {
      url = "github:ryantm/agenix";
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

    # work-only private config (encrypted secrets + work-profile Nix modules)
    work-config = {
      url = "git+ssh://git@github.com/drop-stones/work-config";
      flake = false;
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

      systems = [
        "x86_64-linux"
        "x86_64-darwin"
      ];
      forAllSystems = inputs.nixpkgs.lib.genAttrs systems;

      # Format + lint Nix on every commit. `nix develop` once per machine
      # installs the git pre-commit hook; `nix flake check` runs the same checks.
      preCommit = forAllSystems (
        system:
        inputs.git-hooks.lib.${system}.run {
          src = ./.;
          hooks = {
            nixfmt.enable = true;
            statix.enable = true;
            deadnix.enable = true;
          };
        }
      );
    in
    {
      # Custom Nix library (e.g. mkNixosHost), exported for downstream flakes
      # that build hosts on top of this configuration.
      lib = localLib;

      nixosConfigurations = {
        nixos = import ./hosts/nixos args;
        nixos-wsl = import ./hosts/wsl args;
        nixos-wsl-work = import ./hosts/wsl-work args;
      };
      darwinConfigurations = {
        darwin = import ./hosts/darwin args;
      };

      checks = forAllSystems (system: {
        pre-commit = preCommit.${system};
      });

      # `nix fmt`: format every Nix file in the repository with nixfmt
      formatter = forAllSystems (system: inputs.nixpkgs.legacyPackages.${system}.nixfmt-tree);

      devShells = forAllSystems (system: {
        default = inputs.nixpkgs.legacyPackages.${system}.mkShell {
          inherit (preCommit.${system}) shellHook;
          buildInputs = preCommit.${system}.enabledPackages;
        };
      });
    };
}
