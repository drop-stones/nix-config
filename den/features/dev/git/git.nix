{ inputs, ... }:
{
  den.aspects.git = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
