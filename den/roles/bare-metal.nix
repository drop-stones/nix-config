# Bare metal: a NixOS install on its own disk (not WSL)
{ den, ... }:
{
  den.aspects.bare-metal.includes = with den.aspects; [
    boot
    disko
    zram
    firmware
  ];
}
