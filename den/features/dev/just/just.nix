{ inputs, ... }:
{
  den.aspects.just = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
