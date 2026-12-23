{ inputs, ... }:
{
  den.aspects.fd = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
