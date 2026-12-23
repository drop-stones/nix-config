{ inputs, ... }:
{
  den.aspects.fzf = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
