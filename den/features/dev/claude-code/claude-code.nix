{ inputs, ... }:
{
  den.aspects.claude-code = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
