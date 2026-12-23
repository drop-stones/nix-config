# Wine: Windows compatibility layer for running .exe files
{
  den.aspects.wine.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.wineWow64Packages.stable ];
    };
}
