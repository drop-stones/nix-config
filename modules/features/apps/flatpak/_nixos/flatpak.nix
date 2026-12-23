{ pkgs, ... }:
{
  # Flatpak runtime. Provides the daemon and xdg-portal integration;
  # individual package installs are declared per app (e.g.
  # modules/features/apps/bambu-studio/) via the nix-flatpak home-manager
  # module (see ../_homeManager/).
  services.flatpak.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };
}
