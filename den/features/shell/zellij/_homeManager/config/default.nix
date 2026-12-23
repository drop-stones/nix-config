{
  pkgs,
  localLib,
  zellij-hud-wasm,
  zellij-loom-wasm,
  im-switch-wasm,
  zellij-dispatch-wasm,
  ...
}:
{
  # Plugin locations in plugins.kdl are `@name@` placeholders for the release
  # wasm files fetched as flake inputs (see flake.nix).
  xdg.configFile."zellij/config.kdl".source =
    pkgs.replaceVars
      (localLib.concatConfig {
        inherit pkgs;
        dir = ./.;
        ext = "kdl";
        outName = "zellij-config.kdl";
      })
      {
        zellij_hud = "${zellij-hud-wasm}";
        zellij_loom = "${zellij-loom-wasm}";
        im_switch = "${im-switch-wasm}";
        zellij_dispatch = "${zellij-dispatch-wasm}";
      };
}
