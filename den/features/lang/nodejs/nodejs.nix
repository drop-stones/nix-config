{ inputs, ... }:
{
  den.aspects.nodejs = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
