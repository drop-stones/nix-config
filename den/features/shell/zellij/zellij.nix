{ inputs, ... }:
{
  den.aspects.zellij = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
