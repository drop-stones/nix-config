# Exports every aspect as the `nix-config` den namespace (flake output
# denful.nix-config) so other flakes can build hosts from them. Hosts here
# are unaffected.
{ config, ... }:
{
  flake.denful.nix-config = builtins.removeAttrs config.den.aspects [ "_" ];
}
