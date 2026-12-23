# niri: scrollable-tiling Wayland compositor
{ inputs, ... }:
{
  den.aspects.niri = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
