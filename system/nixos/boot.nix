{ pkgs, ... }:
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

    # use latest linux kernel
    kernelPackages = pkgs.linuxPackages_latest;
  };
}
