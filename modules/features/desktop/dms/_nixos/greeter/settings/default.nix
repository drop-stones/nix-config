{ pkgs, ... }:
let
  greeterSettingsDir = pkgs.writeTextDir "settings.json" (builtins.readFile ./settings.json);
in
{
  programs.dms-greeter = {
    configFiles = [ "${greeterSettingsDir}/settings.json" ];
  };
}
