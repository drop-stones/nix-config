{ pkgs, ... }:
{
  programs.yazi = {
    flavors."tokyo-night" = pkgs.fetchFromGitHub {
      owner = "BennyOe";
      repo = "tokyo-night.yazi";
      rev = "8e6296f14daff24151c736ebd0b9b6cd89b02b03";
      hash = "sha256-LArhRteD7OQRBguV1n13gb5jkl90sOxShkDzgEf3PA0=";
    };
    # yazi can't always detect the terminal background (it fails the OSC query on
    # some terminals and falls back to light), so pin both to the dark flavor.
    theme.flavor = {
      dark = "tokyo-night";
      light = "tokyo-night";
    };
  };
}
