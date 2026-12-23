_: {
  # Declarative user-level Flatpak management. Individual apps live
  # in their own modules (e.g. modules/features/apps/bambu-studio/) and extend
  # services.flatpak.packages.
  services.flatpak.remotes = [
    {
      name = "flathub";
      location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
    }
  ];
}
