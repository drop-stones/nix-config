# DMS (Dux Modular Shell): desktop shell and greeter
{ inputs, ... }:
{
  flake-file.inputs = {
    # Pinned to a release series; bump together with `dms-greeter`
    # (dux-greeter has no `stable` branch).
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable-2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Greeter, split out of the shell in 2.1. Pinned to the same release
    # series as `dms`.
    dms-greeter = {
      url = "github:duxlabs-dev/dux-greeter/stable-2.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Day and night wallpapers, built into pkgs.wallpapers (_pkgs/)
    wallpapers = {
      url = "github:drop-stones/wallpapers";
      flake = false;
    };
  };

  den.aspects.dms = {
    nixos = {
      imports = [
        inputs.dms-greeter.nixosModules.default
        (inputs.import-tree ./_nixos)
      ];

      # Used by day-night-wallpaper/ and greeter-wallpaper/
      nixpkgs.overlays = [
        (final: _prev: {
          wallpapers = final.callPackage ./_pkgs/wallpapers.nix { src = inputs.wallpapers; };
        })
      ];
    };
    homeManager.imports = [
      inputs.dms.homeModules.dank-material-shell
      (inputs.import-tree ./_homeManager)
    ];
  };
}
