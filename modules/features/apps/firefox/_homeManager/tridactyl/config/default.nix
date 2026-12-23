{ lib, pkgs, ... }:
{
  # Concatenate the *.vim fragments in file name order
  xdg.configFile."tridactyl/tridactylrc".source = pkgs.writeText "tridactylrc" (
    lib.concatMapStringsSep "\n\n" builtins.readFile (
      lib.filter (lib.hasSuffix ".vim") (lib.filesystem.listFilesRecursive ./.)
    )
  );
}
