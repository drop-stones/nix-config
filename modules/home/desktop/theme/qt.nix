# Qt theme settings configured to follow GTK Adwaita style
{ pkgs, ... }:
{
  qt = {
    enable = true;
    # Qt's built-in gtk3 platform theme reads GTK settings (icon theme, dark
    # preference). There is no Qt platform theme named "adwaita": that value
    # only installs window decorations, leaving Qt apps (DMS, fcitx's tray
    # icon) without the Adwaita icon theme.
    platformTheme.name = "gtk3";
    style = {
      name = "adwaita-dark";
      package = pkgs.adwaita-qt;
    };
  };
}
