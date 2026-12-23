{ inputs, ... }:
{
  den.aspects.bat = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
