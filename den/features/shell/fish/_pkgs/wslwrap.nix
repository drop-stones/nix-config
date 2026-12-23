{
  lib,
  fishPlugins,
  src,
}:
fishPlugins.buildFishPlugin {
  pname = "wslwrap.fish";
  version = "unstable";

  inherit src;

  meta = {
    description = "Auto-switch Linux/Windows executables in WSL2";
    homepage = "https://github.com/drop-stones/wslwrap.fish";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
