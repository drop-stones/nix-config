# den: aspect-oriented host configurations (https://den.denful.dev).
# Every file under den/ is a flake-parts module, loaded with import-tree.
# Hosts move here one at a time from flake.nix's nixosConfigurations.
{ inputs, ... }:
{
  imports = [ inputs.den.flakeModule ];
}
