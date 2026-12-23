{ inputs, ... }:
{
  den.aspects.xwayland-satellite = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
