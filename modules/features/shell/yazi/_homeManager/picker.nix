_:
let
  move = on: step: desc: {
    inherit on desc;
    # `app:` because a plain `plugin` is ignored while typing in an input
    run = "app:plugin picker -- ${step}";
  };
in
{
  # Pick files, directories and lines in a popup over yazi that looks like tv,
  # which itself would take over the whole terminal
  programs.yazi = {
    plugins.picker = ./picker.yazi;

    # Load it at startup, so that it opens before the next key is read. Its
    # entry is sync, and sync code can't `require` the plugin's other files.
    initLua = ''require("picker")'';

    keymap = {
      mgr.prepend_keymap = [
        {
          on = "z";
          run = "plugin picker files";
          desc = "Find a file";
        }
        {
          on = "Z";
          run = "plugin picker dirs";
          desc = "Jump to a zoxide directory or a ghq repository";
        }
        {
          on = "S";
          run = "plugin picker text";
          desc = "Search file contents and open the line";
        }
      ];

      # In other inputs they still recall the history
      input.prepend_keymap = [
        (move "<Down>" "1" "Next item, or next input in the history")
        (move "<Up>" "-1" "Previous item, or previous input in the history")
      ];
    };
  };
}
