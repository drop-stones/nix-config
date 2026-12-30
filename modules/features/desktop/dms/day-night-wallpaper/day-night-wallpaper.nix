# Desktop wallpapers from pkgs.wallpapers, by season and time of day
_: {
  den.aspects.dms.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Link the wallpapers to a stable path so DMS never keeps pointing at a
      # store path that a flake update and GC have removed.
      wallpaperRoot = "${config.xdg.dataHome}/wallpapers";
    in
    {
      xdg.dataFile."wallpapers".source = pkgs.wallpapers;

      programs.dank-material-shell = {
        # Asks pick-wallpaper (from the wallpapers flake) which one to show.
        plugins.dayNightWallpaper = {
          src = ./plugin;
          settings = {
            inherit wallpaperRoot;
            pickCommand = lib.getExe pkgs.pick-wallpaper;
          };
        };

        # The plugin changes the wallpaper; DMS only does so for its "next"
        # action, which picks a random one from the current folder.
        session = {
          wallpaperCyclingEnabled = false;
          wallpaperCyclingRandom = true;
        };
      };
    };
}
