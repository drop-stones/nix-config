# desktop: AMD desktop PC
{ den, ... }:
{
  den.hosts.x86_64-linux.desktop.users.drop-stones = { };

  den.aspects.desktop = {
    includes = with den.aspects; [
      base
      bare-metal
      workstation
      gaming
    ];

    nixos = {
      imports = [ ./_hardware-configuration.nix ];

      disko.devices.disk.main.device = "/dev/nvme0n1";

      # The release this machine was first installed with. Never bump it on
      # upgrades: it pins defaults of stateful data, not the package set.
      system.stateVersion = "26.05";
    };
  };
}
