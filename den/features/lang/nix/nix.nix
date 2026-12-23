{ inputs, ... }:
{
  den.aspects.nix = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
