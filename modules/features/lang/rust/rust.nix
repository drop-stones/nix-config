{ inputs, ... }:
{
  den.aspects.rust = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
