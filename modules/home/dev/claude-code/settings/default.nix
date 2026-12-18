{ lib, ... }:
{
  programs.claude-code.settings = lib.importJSON ./settings.json;
}
