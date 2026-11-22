# ghq: Remote repository management made easy
# Clones into ~/ghq/<host>/<owner>/<repo> (the default root).
{ pkgs, ... }:
{
  home.packages = [ pkgs.ghq ];
}
