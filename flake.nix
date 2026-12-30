# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  description = "drop-stones' nix configuration for NixOS/WSL2";

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  inputs = {
    betterescape-fish = {
      url = "github:drop-stones/betterescape.fish";
      flake = false;
    };
    claude-plugins-official = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };
    den.url = "github:denful/den/v0.21.0";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable-2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-greeter = {
      url = "github:duxlabs-dev/dux-greeter/stable-2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-file.url = "github:denful/flake-file";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    im-switch-wasm = {
      url = "file+https://github.com/drop-stones/im-switch.zellij/releases/latest/download/im-switch.wasm";
      flake = false;
    };
    import-tree.url = "github:denful/import-tree";
    initcache-fish = {
      url = "github:drop-stones/initcache.fish";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    nix-hazkey = {
      url = "github:aster-void/nix-hazkey";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    nvim-config = {
      url = "github:drop-stones/nvim-config";
      flake = false;
    };
    wallpapers = {
      url = "github:drop-stones/wallpapers";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wslexe = {
      url = "github:drop-stones/wslexe";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
    zellij-dispatch-wasm = {
      url = "file+https://github.com/drop-stones/zellij-dispatch/releases/latest/download/zellij-dispatch.wasm";
      flake = false;
    };
    zellij-hud-wasm = {
      url = "file+https://github.com/drop-stones/zellij-hud/releases/latest/download/zellij-hud.wasm";
      flake = false;
    };
    zellij-loom-wasm = {
      url = "file+https://github.com/drop-stones/zellij-loom/releases/latest/download/zellij-loom.wasm";
      flake = false;
    };
  };
}
