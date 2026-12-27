# Ctrl+R (history) and Ctrl+T (completion picked by the command line)
{ config, lib, ... }:
let
  cfg = config.programs.television;
in
{
  # Bind the keys ourselves: Home Manager's integration would bind them
  # before fish_vi_key_bindings (order 1100), which resets key bindings
  programs.television.enableFishIntegration = false;
  programs.fish.interactiveShellInit = lib.mkOrder 1200 ''
    source ${cfg.package}/share/television/completion.fish
  '';

  # Ctrl+R runs `tv fish-history`, a channel tv ships but does not install
  xdg.configFile."television/cable/fish-history.toml".source =
    "${cfg.package}/share/cable/unix/fish-history.toml";
}
