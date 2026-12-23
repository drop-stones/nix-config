{ inputs, ... }:
{
  den.aspects.ripgrep = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
