# Desktop wallpapers from pkgs.wallpapers (../_pkgs/), by time of day
_: {
  den.aspects.dms.homeManager =
    { config, pkgs, ... }:
    let
      # Link the wallpapers to a stable path so DMS never keeps pointing at a
      # store path that a flake update and GC have removed.
      root = "${config.xdg.dataHome}/wallpapers";
    in
    {
      xdg.dataFile."wallpapers".source = pkgs.wallpapers;

      programs.dank-material-shell = {
        # Switches between the day/ and night/ folders at sunrise and sunset.
        plugins.dayNightWallpaper = {
          src = ./plugin;
          settings = {
            dayFolder = "${root}/day";
            nightFolder = "${root}/night";
          };
        };

        # Within the current folder, pick a random wallpaper every hour.
        session = {
          wallpaperCyclingEnabled = true;
          wallpaperCyclingRandom = true;
          wallpaperCyclingInterval = 60 * 60;
        };
      };
    };
}
