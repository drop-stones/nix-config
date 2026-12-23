{ inputs, ... }:
{
  den.aspects.alacritty = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
