# zellij config.kdl: the *.kdl fragments here, concatenated in file name order.
# Plugin locations in plugins.kdl are `@name@` placeholders for the release
# wasm files fetched as flake inputs below.
{ inputs, lib, ... }:
{
  # Latest release wasm, loaded from the store. zellij never re-downloads a
  # cached plugin URL, so `nix flake update` is the update path.
  flake-file.inputs = {
    zellij-hud-wasm = {
      url = "file+https://github.com/drop-stones/zellij-hud/releases/latest/download/zellij-hud.wasm";
      flake = false;
    };
    zellij-loom-wasm = {
      url = "file+https://github.com/drop-stones/zellij-loom/releases/latest/download/zellij-loom.wasm";
      flake = false;
    };
    im-switch-wasm = {
      url = "file+https://github.com/drop-stones/im-switch.zellij/releases/latest/download/im-switch.wasm";
      flake = false;
    };
    zellij-dispatch-wasm = {
      url = "file+https://github.com/drop-stones/zellij-dispatch/releases/latest/download/zellij-dispatch.wasm";
      flake = false;
    };
  };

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
