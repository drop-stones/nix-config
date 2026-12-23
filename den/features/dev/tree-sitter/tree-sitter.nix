{ inputs, ... }:
{
  den.aspects.tree-sitter = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
