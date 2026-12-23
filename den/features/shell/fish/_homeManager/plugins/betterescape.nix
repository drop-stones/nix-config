{ pkgs, ... }:
{
  programs.fish = {
    # betterescape.fish: 🐟⎋ Vi-mode escape sequences for fish shell
    plugins = [
      {
        name = "betterescape.fish";
        inherit (pkgs.fishPlugins.betterescape) src;
      }
    ];

    # settings
    interactiveShellInit = ''
      set -g betterescape_sequence jk
      set -g betterescape_timeout 150 # ms
    '';
  };
}
