# fish: login shell for the user
{ inputs, lib, ... }:
{
  # Plugins built in _pkgs/
  flake-file.inputs = {
    betterescape-fish = {
      url = "github:drop-stones/betterescape.fish";
      flake = false;
    };
    initcache-fish = {
      url = "github:drop-stones/initcache.fish";
      flake = false;
    };
  };

  den.aspects.fish =
    { host, ... }:
    {
      nixos = {
        imports = [ (inputs.import-tree ./_nixos) ];

        # Plugins not in nixpkgs, built from flake inputs (_pkgs/)
        nixpkgs.overlays = [
          (final: prev: {
            fishPlugins = prev.fishPlugins // {
              betterescape = final.callPackage ./_pkgs/betterescape.nix { src = inputs.betterescape-fish; };
              initcache = final.callPackage ./_pkgs/initcache.nix { src = inputs.initcache-fish; };
            };
          })
        ];
      };
      # _wsl/: Windows interop (msys2, wslexe-aware which)
      homeManager.imports = [
        (inputs.import-tree ./_homeManager)
      ]
      ++ lib.optional host.wsl.enable (inputs.import-tree ./_wsl);
      user =
        { pkgs, ... }:
        {
          shell = pkgs.fish;
        };
    };
}
