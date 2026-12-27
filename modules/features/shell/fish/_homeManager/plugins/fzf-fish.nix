{
  pkgs,
  config,
  lib,
  ...
}:
lib.mkIf config.programs.fzf.enable {
  programs.fish = {
    # fzf-fish: 🔍🐟 Fzf plugin for Fish
    plugins = [
      {
        name = "fzf.fish";
        inherit (pkgs.fishPlugins.fzf-fish) src;
      }
    ];

    # fzf-fish settings: television binds Ctrl+R
    interactiveShellInit = ''
      fzf_configure_bindings \
        --history= \
        --directory= \
        --git_log= \
        --git_status= \
        --processes= \
        --variables=
    '';
  };

  # disable fzf integration
  programs.fzf.enableFishIntegration = false;
}
