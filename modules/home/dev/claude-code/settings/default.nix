_: {
  # Base settings for every host. Other modules (and downstream flakes such
  # as the work host) add to these: lists like permissions.allow are merged.
  programs.claude-code.settings = {
    "$schema" = "https://json.schemastore.org/claude-code-settings.json";
    model = "opus";

    permissions = {
      allow = [
        # Read-only inspection
        "Bash(ls:*)"
        "Bash(cat:*)"
        "Bash(echo:*)"
        "Bash(head:*)"
        "Bash(tail:*)"
        "Bash(wc:*)"
        "Bash(readlink:*)"
        "Bash(find:*)"
        "Bash(fd:*)"
        "Bash(grep:*)"
        "Bash(rg:*)"
        "Bash(systemctl:*)"
        "Bash(journalctl:*)"

        # Read-only git
        "Bash(git log:*)"
        "Bash(git diff:*)"
        "Bash(git status:*)"
        "Bash(git show:*)"
        "Bash(git blame:*)"
        "Bash(git ls-files:*)"
        "Bash(git rev-parse:*)"
        "Bash(git describe:*)"

        # Nix
        "Bash(nix:*)"
        "Bash(nix-store:*)"
        "Bash(home-manager:*)"

        "Bash(gh:*)"
        "WebSearch"
      ];

      # Git commands that change state always ask, even where another rule
      # (or the sandbox's auto-allow) would let them run. ask beats allow.
      ask = [
        "Bash(git add:*)"
        "Bash(git am:*)"
        "Bash(git apply:*)"
        "Bash(git branch:*)"
        "Bash(git checkout:*)"
        "Bash(git cherry-pick:*)"
        "Bash(git clean:*)"
        "Bash(git commit:*)"
        "Bash(git merge:*)"
        "Bash(git mv:*)"
        "Bash(git pull:*)"
        "Bash(git push:*)"
        "Bash(git rebase:*)"
        "Bash(git reset:*)"
        "Bash(git restore:*)"
        "Bash(git revert:*)"
        "Bash(git rm:*)"
        "Bash(git stash:*)"
        "Bash(git switch:*)"
        "Bash(git tag:*)"
      ];
    };
  };
}
