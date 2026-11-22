{ lib, ... }:
{
  # DMS needs every field of a bar config, so start from the upstream default
  # bar (exported verbatim from DMS 2.1 SettingsSpec.js barConfigs.def[0]) and
  # override only what we change. Re-export default-bar.json on DMS upgrades.
  programs.dank-material-shell.settings.barConfigs = [
    (
      lib.importJSON ./default-bar.json
      // {
        autoHide = true;
        spacing = 0;
        innerPadding = 4; # pre-2.1 default, kept to preserve the current look
        # match popupTransparency (settings/theme.nix)
        transparency = 0.8;
        widgetTransparency = 0.8;
      }
    )
  ];
}
