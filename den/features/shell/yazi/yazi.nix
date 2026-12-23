{ inputs, lib, ... }:
{
  den.aspects.yazi =
    { host, ... }:
    {
      # _wsl/: openers that hand files to Windows programs
      homeManager.imports = [
        (inputs.import-tree ./_homeManager)
      ]
      ++ lib.optional host.wsl.enable (inputs.import-tree ./_wsl);
    };
}
