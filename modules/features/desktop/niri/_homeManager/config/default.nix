{ lib, ... }:
{
  # Concatenate the *.kdl fragments in file name order. `text` is of type
  # lines, so hosts can append host-specific config (e.g. with lib.mkAfter).
  xdg.configFile."niri/config.kdl".text = lib.concatMapStringsSep "\n\n" builtins.readFile (
    lib.filter (lib.hasSuffix ".kdl") (lib.filesystem.listFilesRecursive ./.)
  );
}
