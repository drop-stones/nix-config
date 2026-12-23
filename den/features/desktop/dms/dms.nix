# DMS (Dux Modular Shell): desktop shell and greeter
{
  den.aspects.dms = {
    nixos.imports = [ ./_nixos ];
    homeManager.imports = [ ./_homeManager ];
  };
}
