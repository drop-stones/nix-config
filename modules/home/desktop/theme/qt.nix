# Qt theme settings following GTK (and so DMS's light/dark mode)
_: {
  qt = {
    enable = true;
    # Qt's built-in gtk3 platform theme reads the GTK settings: icon theme
    # and palette, which follows DMS's light/dark mode. There is no Qt
    # platform theme named "adwaita" (that value only installs window
    # decorations), and no style override, since the archived adwaita-qt
    # style pinned dark.
    platformTheme.name = "gtk3";
  };
}
