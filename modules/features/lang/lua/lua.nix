{ inputs, ... }:
{
  den.aspects.lua = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
