{ nix-flatpak, ... }:
{
  # Declarative user-level Flatpak management. Individual apps live
  # in their own modules (e.g. den/features/apps/bambu-studio/) and extend
  # services.flatpak.packages.
  imports = [ nix-flatpak.homeManagerModules.nix-flatpak ];

  services.flatpak.remotes = [
    {
      name = "flathub";
      location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
    }
  ];
}
