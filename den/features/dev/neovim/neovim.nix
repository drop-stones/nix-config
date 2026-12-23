{ inputs, ... }:
{
  den.aspects.neovim = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
