{ inputs, ... }:
{
  den.aspects.fcitx5 = {
    homeManager.imports = [
      inputs.nix-hazkey.homeModules.hazkey
      (inputs.import-tree ./_homeManager)
    ];
  };
}
