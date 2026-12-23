{ inputs, ... }:
{
  den.aspects.ssh = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
