# Hosts built by den from the existing module tree (system/, hosts/<name>/,
# home/), which still expects its specialArgs. Hosts leave this bridge as
# their features move into aspects.
{
  inputs,
  localLib,
  lib,
  ...
}:
let
  # host name -> platform
  hosts = {
    desktop = "nixos";
    wsl = "wsl";
    macbook = "nixos";
  };

  hostArgs =
    name: platform:
    localLib.mkNixosHostArgs {
      inputs = inputs // {
        inherit localLib;
      };
      hostDir = ../hosts + "/${name}";
      inherit platform;
      system = "x86_64-linux";
    };
in
{
  den.hosts.x86_64-linux = lib.mapAttrs (name: platform: {
    instantiate =
      args: inputs.nixpkgs.lib.nixosSystem (args // { inherit (hostArgs name platform) specialArgs; });
  }) hosts;

  den.aspects = lib.mapAttrs (name: platform: {
    nixos.imports = (hostArgs name platform).modules;
  }) hosts;
}
