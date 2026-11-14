{ host, ... }:
{
  home = {
    inherit (host.user) username homeDirectory;
    # Pinned on purpose; see system/nixos/system.nix.
    stateVersion = "26.05";
  };
}
