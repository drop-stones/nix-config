{ lib, pkgs, ... }:
{
  # Concatenate the *.kdl fragments in file name order
  xdg.configFile."niri/config.kdl".source = pkgs.writeText "niri-config.kdl" (
    lib.concatMapStringsSep "\n\n" builtins.readFile (
      lib.filter (lib.hasSuffix ".kdl") (lib.filesystem.listFilesRecursive ./.)
    )
  );
}
