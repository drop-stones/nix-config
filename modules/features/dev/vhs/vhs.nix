{ inputs, ... }:
{
  den.aspects.vhs = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
