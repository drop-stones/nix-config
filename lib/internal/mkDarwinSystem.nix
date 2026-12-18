# mkDarwinSystem :: {
#   host: { user: { username: string, ... }, platform: string, ... },
#   system: string,
#   systemModules: [ module ],
#   homeModules: [ module ],
#   specialArgs: attrs,
# } -> darwinSystem
#
# Build a darwin system configuration and integrate Home Manager:
# - appends home-manager.darwinModules.home-manager to the darwin module list
# - reuses the same pkgs set between darwin and Home Manager
# - forwards specialArgs to Home Manager via extraSpecialArgs
# - imports the given Home Manager modules for the specified user
{ home-manager, nix-darwin, ... }:
{
  host,
  system,
  systemModules,
  homeModules,
  specialArgs,
  ...
}:
nix-darwin.lib.darwinSystem {
  inherit system specialArgs;

  modules = systemModules ++ [
    home-manager.darwinModules.home-manager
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
