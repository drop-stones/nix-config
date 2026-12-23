{ inputs, ... }:
{
  den.aspects.markdown = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
