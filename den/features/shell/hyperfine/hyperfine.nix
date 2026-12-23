{ inputs, ... }:
{
  den.aspects.hyperfine = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
