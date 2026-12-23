{ inputs, ... }:
{
  den.aspects.lazydocker = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
