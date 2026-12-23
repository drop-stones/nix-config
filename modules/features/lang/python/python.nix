{ inputs, ... }:
{
  den.aspects.python = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
