{ inputs, ... }:
{
  den.aspects.ghq = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
