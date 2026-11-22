{ lib, ... }:
let
  # Fields DMS derives from the global interface density
  # (DensityPresets.js); leaving them out lets the bar follow `density`.
  densityFields = [
    "innerPadding"
    "widgetPadding"
  ];
in
{
  # DMS needs every field of a bar config, so start from the upstream default
  # bar (exported verbatim from DMS 2.1 SettingsSpec.js barConfigs.def[0]) and
  # override only what we change. Re-export default-bar.json on DMS upgrades.
  programs.dank-material-shell.settings.barConfigs = [
    (
      removeAttrs (lib.importJSON ./default-bar.json) densityFields
      // {
        autoHide = true;
        spacing = 0;
        # match popupTransparency (settings/theme.nix)
        transparency = 0.8;
        widgetTransparency = 0.8;
      }
    )
  ];
}
