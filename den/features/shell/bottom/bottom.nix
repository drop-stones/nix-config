{ inputs, ... }:
{
  den.aspects.bottom = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
