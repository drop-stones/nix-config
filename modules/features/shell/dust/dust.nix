{ inputs, ... }:
{
  den.aspects.dust = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
