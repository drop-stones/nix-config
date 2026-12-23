{ inputs, ... }:
{
  den.aspects.github-cli = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
