{ inputs, ... }:
{
  den.aspects.direnv = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
