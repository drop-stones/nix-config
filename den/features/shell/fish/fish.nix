# fish: login shell for the user
{ inputs, lib, ... }:
{
  den.aspects.fish =
    { host, ... }:
    {
      nixos.imports = [ (inputs.import-tree ./_nixos) ];
      # _wsl/: Windows interop (wslwrap, msys2)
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
