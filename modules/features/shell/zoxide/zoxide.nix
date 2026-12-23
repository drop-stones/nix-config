{ inputs, ... }:
{
  den.aspects.zoxide = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
