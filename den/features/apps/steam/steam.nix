# Steam: games, GameMode and controller support
{
  den.aspects.steam = {
    nixos.imports = [ ./_nixos ];
    homeManager.imports = [ ./_homeManager ];
  };
}
