{ inputs, ... }:
{
  den.aspects.lazygit = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
