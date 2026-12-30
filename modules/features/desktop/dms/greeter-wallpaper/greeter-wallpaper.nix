# Greeter wallpaper from pkgs.wallpapers, by season and time of day
_: {
  den.aspects.dms.nixos =
    { pkgs, ... }:
    let
      greeterSessionFile = "/var/lib/dms-greeter-wallpaper/session.json";

      greeterWallpaperScript = pkgs.writeTextFile {
        name = "dms-greeter-wallpaper";
        text = builtins.readFile ./dms-greeter-wallpaper.fish;
        destination = "/bin/dms-greeter-wallpaper";
      };
    in
    {
      programs.dms-greeter = {
        configFiles = [ greeterSessionFile ];
      };

      systemd.services.dms-greeter-wallpaper = {
        description = "Pick time-based wallpaper for DMS greeter";
        before = [ "greetd.service" ];
        wantedBy = [ "greetd.service" ];
        path = with pkgs; [
          coreutils
          pick-wallpaper
        ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.fish}/bin/fish --no-config ${greeterWallpaperScript}/bin/dms-greeter-wallpaper";
        };
        environment = {
          WALLPAPER_DIR = pkgs.wallpapers;
          OUTPUT_FILE = greeterSessionFile;
        };
      };
    };
}
