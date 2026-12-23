# Boot: systemd-boot on UEFI and the latest kernel
{
  den.aspects.boot.nixos =
    { pkgs, lib, ... }:
    {
      boot = {
        loader = {
          # systemd-boot: An easy-to-configure UEFI boot manager
          systemd-boot = {
            enable = true;
            # keep the 500M ESP from filling up with old kernels
            configurationLimit = 10;
          };
          efi.canTouchEfiVariables = true;
        };

        # use latest linux kernel; hosts with a patched kernel (e.g. apple-t2)
        # override it
        kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
      };
    };
}
