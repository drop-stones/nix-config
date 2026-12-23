# nixpkgs setup shared by every host
{ den, inputs, ... }:
{
  # pkgs.unstable: packages that need a newer version than the release channel
  den.aspects.nixpkgs.nixos.nixpkgs.overlays = [
    (final: _prev: {
      unstable = import inputs.nixpkgs-unstable {
        inherit (final.stdenv.hostPlatform) system;
        inherit (final) config;
      };
    })
  ];

  den.schema.host.includes = [ den.aspects.nixpkgs ];
}
