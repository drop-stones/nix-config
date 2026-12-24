# Neovim, with its config from the nvim-config flake input
{ inputs, lib, ... }:
let
  src = inputs.nvim-config.outPath;
in
{
  flake-file.inputs.nvim-config = {
    url = "github:drop-stones/nvim-config";
    flake = false;
  };

  den.aspects.neovim.homeManager = {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
    };

    # install to $XDG_CONFIG_HOME/nvim
    # NOTE: lazy.nvim creates lazy-lock.json/lazyvim.json, so link each file
    #       on its own and keep the directory writable. (`recursive = true`
    #       would not do: Home Manager's generated nvim/init.lua would win.)
    xdg.configFile = lib.listToAttrs (
      map (
        file:
        let
          path = toString file;
        in
        # attribute names cannot carry the store path's context
        lib.nameValuePair "nvim/${builtins.unsafeDiscardStringContext (lib.removePrefix "${src}/" path)}" {
          source = path;
        }
      ) (lib.filesystem.listFilesRecursive src)
    );
  };
}
