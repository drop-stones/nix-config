{ inputs, ... }:
{
  den.aspects.television = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
