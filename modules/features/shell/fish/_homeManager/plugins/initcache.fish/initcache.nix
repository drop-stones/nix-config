{ pkgs, ... }:
{
  # initcache: 🐟⚡ Cache Fish init for faster startup
  programs.fish.plugins = [
    {
      name = "initcache.fish";
      inherit (pkgs.fishPlugins.initcache) src;
    }
  ];
}
