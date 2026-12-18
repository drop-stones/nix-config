{ host, lib, ... }:
{
  # Skipped on the work profile, which deploys its own settings.json via agenix
  programs.claude-code.settings = lib.mkIf (host.user.profile != "work") (
    lib.importJSON ./settings.json
  );
}
