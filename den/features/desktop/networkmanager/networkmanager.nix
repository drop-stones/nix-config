{ inputs, ... }:
{
  den.aspects.networkmanager = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
    user.extraGroups = [ "networkmanager" ];
  };
}
