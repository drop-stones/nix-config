{ config, pkgs, ... }:
{
  # Claude Code: an agentic coding tool
  programs.claude-code = {
    enable = true;
    package = pkgs.unstable.claude-code;
    # Also exports CLAUDE_CONFIG_DIR
    configDir = "${config.home.homeDirectory}/.config/claude";
  };
}
