{ pkgs, ... }:
{
  programs.fish.plugins = [
    {
      name = "autopair";
      inherit (pkgs.fishPlugins.autopair) src;
    }
  ];
}
