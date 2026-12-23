{ inputs, ... }:
{
  den.aspects.fastfetch = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
