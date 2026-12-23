{ inputs, ... }:
{
  den.aspects.theme = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
