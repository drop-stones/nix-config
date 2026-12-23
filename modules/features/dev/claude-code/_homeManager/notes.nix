{ config, lib, ... }:
let
  inherit (config.my) notesDir;
in
{
  options.my.notesDir = lib.mkOption {
    type = lib.types.str;
    default = "~/ghq/github.com/drop-stones/notes";
    description = "Notes repository whose wiki Claude Code loads as context and whose inbox it may write to.";
  };

  config.programs.claude-code = {
    context = ''
      ## Personal Context

      @${notesDir}/wiki/CONTEXT.md
    '';
    settings.permissions.allow = [
      "Read(${notesDir}/**)"
      "Edit(${notesDir}/raw/inbox/**)"
    ];
  };
}
