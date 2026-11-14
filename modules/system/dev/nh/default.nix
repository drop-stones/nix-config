{ localLib, host, ... }:
localLib.importModules ./. {
  inherit host;
  # nix-darwin has no programs.nh module
  platforms = [
    "nixos"
    "wsl"
  ];
}
