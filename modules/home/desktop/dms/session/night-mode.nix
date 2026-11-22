_: {
  # Night mode is session state since DMS 2.x. nightModeEnabled is the master
  # switch; with automation in "location" mode, DMS warms the screen between
  # sunset and sunrise computed from latitude/longitude (location.nix), also
  # at startup.
  programs.dank-material-shell.session = {
    nightModeEnabled = true;
    nightModeAutoEnabled = true;
    nightModeAutoMode = "location";
  };
}
