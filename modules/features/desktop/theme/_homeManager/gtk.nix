# GTK3/4 theme settings following DMS's time-based light/dark mode
{ pkgs, ... }:
let
  # DMS (matugen) regenerates dank-colors.css on every light/dark switch with
  # the wallpaper palette of the current mode; importing it recolors both
  # GTK3 (adw-gtk3) and GTK4/libadwaita apps. DMS also flips the dconf
  # color-scheme, so nothing here pins dark.
  importDankColors = "@import 'dank-colors.css';\n";
in
{
  gtk = {
    enable = true;
    # adw-gtk3: libadwaita look for GTK3; its colors come from dank-colors.css
    theme = {
      name = "adw-gtk3";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    gtk3.extraCss = importDankColors;
    gtk4.extraCss = importDankColors;
  };
}
