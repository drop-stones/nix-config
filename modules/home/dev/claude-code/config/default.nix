{ lib, ... }:
{
  # mkBefore keeps these global rules ahead of any appended fragments
  programs.claude-code.context = lib.mkBefore (builtins.readFile ./CLAUDE.md);
}
