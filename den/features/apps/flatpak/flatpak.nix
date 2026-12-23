# Flatpak: runtime and declarative app installs (nix-flatpak)
{ inputs, ... }:
{
  den.aspects.flatpak = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
