# mkNixosSystem :: {
#   host: { user: { username: string, ... }, platform: string, ... },
#   system: string,
#   systemModules: [ module ],
#   homeModules: [ module ],
#   specialArgs: attrs,
# } -> nixosSystem
#
# Build a NixOS system configuration and integrate Home Manager:
# - appends home-manager.nixosModules.home-manager to the NixOS module list
# - reuses the same pkgs set between NixOS and Home Manager
# - forwards specialArgs to Home Manager via extraSpecialArgs
# - imports the given Home Manager modules for the specified user
{ lib, home-manager, ... }:
{
  host,
  system,
  systemModules,
  homeModules,
  specialArgs,
  ...
}:
lib.nixosSystem {
  inherit system specialArgs;

  modules = systemModules ++ [
    home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = specialArgs;
        users.${host.user.username}.imports = homeModules;
      };
    }
  ];
}
