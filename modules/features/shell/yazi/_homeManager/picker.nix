_: {
  # Pick files, directories and lines in a popup over yazi, where other pickers
  # (fzf, tv) take over the whole terminal. See picker.yazi/README.md.
  programs.yazi = {
    plugins.picker = ./picker.yazi;

    # Load it at startup, so that it opens before the next key is read. Its
    # entry is sync, and sync code can't `require` the plugin's other files.
    initLua = ''require("picker")'';

    keymap.mgr.prepend_keymap = [
      {
        on = "z";
        run = "plugin picker files";
        desc = "Find a file";
      }
      {
        on = "Z";
        run = "plugin picker zoxide";
        desc = "Jump to a directory with zoxide";
      }
      {
        on = "S";
        run = "plugin picker text";
        desc = "Search file contents and open the line";
      }
    ];
  };
}
