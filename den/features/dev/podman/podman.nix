{ inputs, ... }:
{
  den.aspects.podman = {
    nixos.imports = [ (inputs.import-tree ./_nixos) ];
  };
}
