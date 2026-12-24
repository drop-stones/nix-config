{ inputs, ... }:
{
  # fcitx5-hazkey packaged for NixOS
  flake-file.inputs.nix-hazkey = {
    url = "github:aster-void/nix-hazkey";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  den.aspects.fcitx5 = {
    homeManager.imports = [
      inputs.nix-hazkey.homeModules.hazkey
      (inputs.import-tree ./_homeManager)
    ];
  };
}
