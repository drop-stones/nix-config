{
  den.aspects.power.nixos = {
    # battery and power state over D-Bus (DMS's battery widget reads it)
    services.upower.enable = true;
    # power profiles (performance / balanced / power-saver), switchable from DMS
    services.power-profiles-daemon.enable = true;
  };
}
