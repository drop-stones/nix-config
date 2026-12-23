# DMS (Dux Modular Shell): desktop shell and greeter
{ inputs, ... }:
{
  den.aspects.dms = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
