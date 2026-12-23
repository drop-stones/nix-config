{ pkgs, ... }:
{
  # wslwrap.fish: 🐟🐧 Auto-switch Linux/Windows executables in WSL2
  programs.fish.plugins = [
    {
      name = "wslwrap.fish";
      inherit (pkgs.fishPlugins.wslwrap) src;
    }
  ];
}
