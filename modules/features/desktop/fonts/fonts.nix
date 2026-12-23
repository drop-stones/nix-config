{ inputs, ... }:
{
  den.aspects.fonts = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
  };
}
