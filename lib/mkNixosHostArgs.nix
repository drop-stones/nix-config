# mkNixosHostArgs :: { inputs, hostDir, platform, system, hostOverrides? }
#   -> { system, specialArgs, modules }
#
# The arguments lib.nixosSystem gets for a NixOS-flavored host (used for both
# `nixos` and `wsl` platforms):
# - `inputs` is the host file's args (flake inputs + localLib); it is
#   forwarded as specialArgs, to Home Manager too, so modules can receive
#   `localLib`, `host`, `pkgs-unstable` and the raw flake inputs
# - `host` is the per-user/platform data from data/, passed through
#   `hostOverrides` (used by downstream flakes)
# - imports system/, every module in `hostDir`, and home/ for the user
# Shared by mkNixosHost and den-built hosts (den/) during the den migration.
{ lib, home-manager, ... }@libInputs:
{
  inputs,
  hostDir,
  platform,
  system,
  hostOverrides ? (d: d),
}:
let
  fromRoot = import ./fromRoot.nix libInputs;
  listImports = import ./internal/listImports.nix libInputs;
  mkPkgs = import ./internal/mkPkgs.nix libInputs;

  baseData = import (fromRoot "data") { inherit lib; } platform;
  host = (hostOverrides baseData) // {
    inherit platform;
  };
  specialArgs = inputs // {
    inherit host;
    pkgs-unstable = mkPkgs inputs.nixpkgs-unstable system;
  };
in
{
  inherit system specialArgs;

  modules = [
    (fromRoot "system")
  ]
  ++ listImports { dir = hostDir; }
  ++ [
    home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = specialArgs;
        users.${host.user.username}.imports = [ (fromRoot "home") ];
      };
    }
  ];
}
