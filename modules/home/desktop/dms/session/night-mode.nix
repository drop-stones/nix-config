_: {
  # Night mode is session state since DMS 2.x. nightModeEnabled is the master
  # switch; with automation on, DMS computes the color temperature from the
  # current time (also at startup): warm from 18:00 to 06:00 (DMS defaults).
  programs.dank-material-shell.session = {
    nightModeEnabled = true;
    nightModeAutoEnabled = true;
  };
}
