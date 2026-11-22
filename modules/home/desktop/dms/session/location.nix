let
  # Kyoto; shared by the weather widget and the sunrise/sunset schedule
  latitude = "35.0116";
  longitude = "135.7681";
in
_: {
  programs.dank-material-shell.session = {
    weatherLocation = "Kyoto, KYT";
    weatherCoordinates = "${latitude},${longitude}";
    latitude = builtins.fromJSON latitude;
    longitude = builtins.fromJSON longitude;
  };
}
