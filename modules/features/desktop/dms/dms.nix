# DMS (Dux Modular Shell): desktop shell and greeter
{ inputs, ... }:
{
  den.aspects.dms = {
    nixos.imports = [
      inputs.dms-greeter.nixosModules.default
      (inputs.import-tree ./_nixos)
    ];
    homeManager.imports = [
      inputs.dms.homeModules.dank-material-shell
      (inputs.import-tree ./_homeManager)
    ];
  };
}
