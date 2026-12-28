# Package sets shared by every host
{ den, inputs, ... }:
{
  den.aspects.nixpkgs.nixos = {
    nixpkgs = {
      config.allowUnfree = true;

      # pkgs.unstable: packages that need a newer version than the release channel
      overlays = [
        (final: _prev: {
          unstable = import inputs.nixpkgs-unstable {
            inherit (final.stdenv.hostPlatform) system;
            inherit (final) config;
          };
        })
      ];
    };

    # Home Manager uses the host's pkgs (overlays, unfree) and installs
    # through users.users.<name>.packages
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
    };
  };

  den.schema.host.includes = [ den.aspects.nixpkgs ];

  flake-file.inputs = {
    # Channel tarballs rather than github: inputs, as the 26.11 release notes
    # recommend: smaller downloads, and only commits that passed the channel's tests
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs"; # same version with inputs.nixpkgs
    };
  };
}
