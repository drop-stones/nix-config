# `nix flake check`: drive the picker in a real yazi, since it relies on parts
# of yazi's plugin API that an update may change
{ config, lib, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      home = lib.head (lib.attrValues config.flake.nixosConfigurations.macbook.config.home-manager.users);
      yaziConfig = pkgs.linkFarm "yazi-config" (
        lib.mapAttrs' (name: file: lib.nameValuePair (lib.removePrefix "yazi/" name) file.source) (
          lib.filterAttrs (name: _: lib.hasPrefix "yazi/" name) home.xdg.configFile
        )
      );
    in
    {
      checks.yazi-picker =
        pkgs.runCommand "yazi-picker"
          {
            nativeBuildInputs = [
              home.programs.yazi.package
              (pkgs.python3.withPackages (ps: [ ps.pyte ]))
            ]
            ++ (with pkgs; [
              bat
              eza
              fd
              ghq
              git
              ripgrep
              zoxide
            ]);
            YAZI_CONFIG_HOME = yaziConfig;
          }
          ''
            python3 ${./_test/picker.py}
            touch $out
          '';
    };
}
