{ host, ... }:
{
  programs.alacritty.settings = {
    font = {
      normal = {
        # The generic family also brings the Japanese fallback (fontconfig);
        # macOS has no fontconfig, so name the font there.
        family = if host.platform == "darwin" then "0xProto Nerd Font" else "monospace";
        style = "Regular";
      };
    };
  };
}
