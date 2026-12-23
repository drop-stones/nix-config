{ inputs, ... }:
{
  den.aspects.eza = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
