{ lib, ... }:
{
  # enable vi key bindings: after plugin settings (default order), before
  # key bindings of other features, which switching the mode would reset
  programs.fish.interactiveShellInit = lib.mkOrder 1100 ''
    fish_vi_key_bindings
  '';
}
