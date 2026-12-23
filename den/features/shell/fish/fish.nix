# fish: login shell for the user
{
  den.aspects.fish = {
    nixos.imports = [ ./_nixos ];
    homeManager.imports = [ ./_homeManager ];
    user =
      { pkgs, ... }:
      {
        shell = pkgs.fish;
      };
  };
}
