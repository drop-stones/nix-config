# niri: scrollable-tiling Wayland compositor
{
  den.aspects.niri = {
    nixos.imports = [ ./_nixos ];
    homeManager.imports = [ ./_homeManager ];
  };
}
