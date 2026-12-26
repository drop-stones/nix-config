# Greeter wallpaper from pkgs.wallpapers (../_pkgs/), by time of day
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
          fd
        ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.fish}/bin/fish --no-config ${greeterWallpaperScript}/bin/dms-greeter-wallpaper";
        };
        environment = {
          DAY_DIR = "${pkgs.wallpapers}/day";
          NIGHT_DIR = "${pkgs.wallpapers}/night";
          OUTPUT_FILE = greeterSessionFile;
        };
      };
    };
}
