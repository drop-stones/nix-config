{
  config,
  host,
  lib,
  ...
}:
let
  inherit (config.my) notesDir;
in
{
  options.my.notesDir = lib.mkOption {
    type = lib.types.str;
    default = "~/ghq/github.com/drop-stones/notes";
    description = "Notes repository whose wiki Claude Code loads as context and whose inbox it may write to.";
  };

  # Skipped on the work profile, which deploys its own settings.json and CLAUDE.md via agenix
  config.programs.claude-code = lib.mkIf (host.user.profile != "work") {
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
