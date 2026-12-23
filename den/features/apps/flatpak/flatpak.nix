# Flatpak: runtime and declarative app installs (nix-flatpak)
{
  den.aspects.flatpak = {
    nixos.imports = [ ./_nixos ];
    homeManager.imports = [ ./_homeManager ];
  };
}
