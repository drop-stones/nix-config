{ host, lib, ... }:
{
  # Skipped on the work profile, which deploys its own CLAUDE.md via agenix.
  # mkBefore keeps these global rules ahead of any appended fragments.
  programs.claude-code.context = lib.mkIf (host.user.profile != "work") (
    lib.mkBefore (builtins.readFile ./CLAUDE.md)
  );
}
