_: {
  # Base settings for every host. Other modules (and downstream flakes such
  # as the work host) add to these: lists like permissions.allow are merged.
  programs.claude-code.settings = {
    "$schema" = "https://json.schemastore.org/claude-code-settings.json";
    model = "opus";
  };
}
