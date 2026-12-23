{ inputs, ... }:
{
  den.aspects.cpp = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
