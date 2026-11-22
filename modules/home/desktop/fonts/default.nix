# NixOS installs fonts system-wide (modules/system/desktop/fonts)
{ localLib, host, ... }:
localLib.importModules ./. {
  inherit host;
  platforms = [ "darwin" ];
}
