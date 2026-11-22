{ pkgs-unstable, ... }:
{
  # zellij: A terminal workspace with batteries included
  programs.zellij = {
    enable = true;
    # Follow new releases, which stable does not get
    package = pkgs-unstable.zellij;
  };
}
