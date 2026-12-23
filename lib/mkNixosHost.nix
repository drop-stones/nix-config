# mkNixosHost :: { inputs, hostDir, platform, system, hostOverrides? } -> nixosSystem
#
# Build a NixOS-flavored host from the arguments mkNixosHostArgs describes.
{ lib, ... }@libInputs: args: lib.nixosSystem (import ./mkNixosHostArgs.nix libInputs args)
