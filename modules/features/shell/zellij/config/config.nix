# zellij config.kdl: the *.kdl fragments here, concatenated in file name order.
# Plugin locations in plugins.kdl are `@name@` placeholders for the release
# wasm files fetched as flake inputs (see flake.nix).
{ inputs, lib, ... }:
{
  den.aspects.zellij.homeManager =
    { pkgs, ... }:
    {
      xdg.configFile."zellij/config.kdl".source =
        pkgs.replaceVars
          (pkgs.writeText "zellij-config.kdl" (
            lib.concatMapStringsSep "\n\n" builtins.readFile (
              lib.filter (lib.hasSuffix ".kdl") (lib.filesystem.listFilesRecursive ./.)
            )
          ))
          {
            zellij_hud = "${inputs.zellij-hud-wasm}";
            zellij_loom = "${inputs.zellij-loom-wasm}";
            im_switch = "${inputs.im-switch-wasm}";
            zellij_dispatch = "${inputs.zellij-dispatch-wasm}";
          };
    };
}
