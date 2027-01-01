{ inputs, ... }:
{
  den.aspects.yazi = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
