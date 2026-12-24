# Flatpak: runtime and declarative app installs (nix-flatpak)
{ inputs, ... }:
{
  flake-file.inputs.nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

  den.aspects.flatpak = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
    homeManager.imports = [
      inputs.nix-flatpak.homeManagerModules.nix-flatpak
      (inputs.import-tree ./_homeManager)
    ];
  };
}
