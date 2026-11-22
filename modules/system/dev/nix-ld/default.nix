{ localLib, host, ... }:
localLib.importModules ./. {
  inherit host;
  # nix-darwin has no programs.nix-ld module
  platforms = [
    "nixos"
    "wsl"
  ];
}
