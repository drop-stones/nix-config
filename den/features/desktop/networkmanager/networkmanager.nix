{
  den.aspects.networkmanager = {
    nixos.imports = [ ./_nixos ];
    user.extraGroups = [ "networkmanager" ];
  };
}
