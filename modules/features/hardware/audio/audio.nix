{
  den.aspects.audio.nixos = {
    # PipeWire (enabled for graphical desktops) asks rtkit for realtime
    # priority, so that audio does not crackle under load
    security.rtkit.enable = true;
  };
}
