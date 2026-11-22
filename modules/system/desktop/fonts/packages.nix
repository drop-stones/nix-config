# Installed system-wide so the greeter (another user) gets the same fonts.
# fonts.enableDefaultPackages already brings Noto Sans/Serif CJK and
# Noto Color Emoji.
{ pkgs, ... }:
{
  fonts.packages = with pkgs; [
    # Monospace: Latin and Nerd Font icons
    nerd-fonts._0xproto
    # Noto Sans / Noto Serif for Latin
    noto-fonts
    # Icons used by DMS
    material-symbols
  ];
}
