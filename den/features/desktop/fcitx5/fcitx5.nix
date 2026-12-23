{ inputs, ... }:
{
  den.aspects.fcitx5 = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
