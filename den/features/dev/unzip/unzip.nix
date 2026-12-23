{ inputs, ... }:
{
  den.aspects.unzip = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
