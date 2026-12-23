{ inputs, ... }:
{
  den.aspects.chatgpt = {
    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
