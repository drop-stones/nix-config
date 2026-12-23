{ localLib, ... }:
{
  imports = localLib.listSystemModules [
    "desktop"
    "dev"
    "hardware"
  ];
}
