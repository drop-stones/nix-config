# Hosts built by den from the existing module tree (system/, hosts/<name>/,
# home/), which still expects its specialArgs. Hosts leave this bridge as
# their features move into aspects.
{
  den,
  inputs,
  localLib,
  lib,
  ...
}:
let
  inherit (import ../data/user.nix) username;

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
    # den's wsl battery: imports NixOS-WSL and lets aspects read host.wsl.enable
    wsl.enable = platform == "wsl";
    instantiate =
      args: inputs.nixpkgs.lib.nixosSystem (args // { inherit (hostArgs name platform) specialArgs; });
    users.${username}.classes = [
      "user"
      "homeManager"
    ];
  }) hosts;

  den.aspects =
    lib.mapAttrs (
      name: platform:
      let
        a = hostArgs name platform;
      in
      {
        # Roles by platform: wsl has no desktop, so it gets only the base role
        includes = [
          den.aspects.base
        ]
        ++ lib.optionals (platform == "nixos") [
          den.aspects.workstation
          den.aspects.gaming
        ];

        nixos.imports = a.systemModules ++ [
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = a.specialArgs;
            };
          }
        ];
      }
    ) hosts
    // {
      # The legacy home/ tree; each host passes its own `host` through
      # extraSpecialArgs above
      ${username}.homeManager.imports = [ ../home ];
    };
}
