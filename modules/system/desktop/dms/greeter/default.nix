{
  localLib,
  host,
  dms-greeter,
  ...
}:
{
  imports = [
    dms-greeter.nixosModules.default
    (localLib.importModules ./. { inherit host; })
  ];
}
