# MacBook Pro 13" 2020 (T2). Den builds the host; for now its aspect only
# imports the existing module tree (system/, hosts/macbook/, home/), which
# still expects its specialArgs.
{ inputs, localLib, ... }:
let
  hostArgs = localLib.mkNixosHostArgs {
    inputs = inputs // {
      inherit localLib;
    };
    hostDir = ../../hosts/macbook;
    platform = "nixos";
    system = "x86_64-linux";
  };
in
{
  den.hosts.x86_64-linux.macbook.instantiate =
    args: inputs.nixpkgs.lib.nixosSystem (args // { inherit (hostArgs) specialArgs; });

  den.aspects.macbook.nixos.imports = hostArgs.modules;
}
