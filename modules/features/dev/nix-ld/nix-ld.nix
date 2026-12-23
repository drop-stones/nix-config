{ inputs, ... }:
{
  den.aspects.nix-ld = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
  };
}
