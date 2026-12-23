{ inputs, ... }:
{
  den.aspects.firefox = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
