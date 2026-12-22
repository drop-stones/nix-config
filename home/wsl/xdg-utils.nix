{ pkgs, ... }:
{
  # xdg-open detects WSL and opens files with explorer.exe and URLs with
  # rundll32.exe (both provided by wslexe)
  home.packages = [ pkgs.xdg-utils ];
}
