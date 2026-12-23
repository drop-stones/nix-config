_: {
  programs.dank-material-shell.settings = {
    # Generate colors from the wallpaper (matugen)
    currentThemeName = "dynamic";
    currentThemeCategory = "dynamic";
    widgetBackgroundColor = "sch";

    # Frosted surfaces: niri supports ext-background-effect-v1, so blur keeps
    # translucent popups readable.
    blurEnabled = true;
    popupTransparency = 0.8;
  };
}
