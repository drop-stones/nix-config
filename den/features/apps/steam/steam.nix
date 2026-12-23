# Steam: games, GameMode and controller support
{ inputs, ... }:
{
  den.aspects.steam = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
