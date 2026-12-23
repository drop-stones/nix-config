{
  den.aspects.firmware.nixos = {
    # enable firmware with a license allowing redistribution
    hardware.enableRedistributableFirmware = true;

    # firmware updates via LVFS (`fwupdmgr update`)
    services.fwupd.enable = true;
  };
}
