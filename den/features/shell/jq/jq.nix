{ inputs, ... }:
{
  den.aspects.jq = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
