{ inputs, ... }:
{
  den.aspects.bluetooth = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
  };
}
