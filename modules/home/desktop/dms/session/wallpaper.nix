{
  config,
  wallpapers,
  ...
}:
let
  # Link the wallpapers to a stable path so DMS never keeps pointing at a
  # store path that a flake update and GC have removed.
  root = "${config.xdg.dataHome}/wallpapers/21_9";
  firstIn = mode: builtins.head (builtins.attrNames (builtins.readDir "${wallpapers}/21_9/${mode}"));
in
{
  xdg.dataFile."wallpapers".source = wallpapers;

  programs.dank-material-shell.session = {
    # Switch the light/dark theme on the night mode schedule
    # (themeModeShareGammaSettings defaults to true): light 06:00-18:00.
    themeModeAutoEnabled = true;

    # Remember one wallpaper per mode, seeded from each mode's folder.
    perModeWallpaper = true;
    wallpaperPathLight = "${root}/light/${firstIn "light"}";
    wallpaperPathDark = "${root}/dark/${firstIn "dark"}";

    # Every 3 hours, pick a random wallpaper from the current one's folder.
    wallpaperCyclingEnabled = true;
    wallpaperCyclingRandom = true;
    wallpaperCyclingMode = "interval";
    wallpaperCyclingInterval = 3 * 60 * 60;
  };
}
