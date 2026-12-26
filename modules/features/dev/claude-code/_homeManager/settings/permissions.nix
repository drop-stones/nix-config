_:
let
  # "foo bar" -> "Bash(foo bar:*)": the command with any arguments
  bash = map (cmd: "Bash(${cmd}:*)");
in
{
  programs.claude-code.settings = {
    permissions = {
      # Trust boundary: run freely what stays local and can be undone; ask
      # for what reaches the network, other people, secrets, or cannot be
      # undone. An allow rule also approves a command outside the sandbox
      # (excluded commands such as nix, or an unsandboxed retry).
      allow =
        # Read-only inspection
        bash [
          "ls"
          "cat"
          "echo"
          "head"
          "tail"
          "wc"
          "readlink"
          "find"
          "fd"
          "grep"
          "rg"
          "journalctl"
        ]
        # Read-only systemd queries
        ++ bash (
          builtins.concatMap
            (sub: [
              "systemctl ${sub}"
              "systemctl --user ${sub}"
            ])
            [
              "status"
              "show"
              "cat"
              "is-active"
              "is-enabled"
              "is-failed"
              "list-units"
              "list-timers"
            ]
        )
        # Git: reading, and local history changes the reflog can undo
        ++ bash [
          "git log"
          "git diff"
          "git status"
          "git show"
          "git blame"
          "git ls-files"
          "git rev-parse"
          "git describe"
          "git reflog"
          "git add"
          "git am"
          "git apply"
          "git branch"
          "git cherry-pick"
          "git commit"
          "git merge"
          "git mv"
          "git rebase"
          "git revert"
          "git rm"
          "git stash"
          "git switch"
          "git tag"
        ]
        # Nix: evaluate, build and inspect. nix runs outside the sandbox, so
        # commands that run arbitrary programs (run, shell, develop) and ones
        # that change the profile or the store ask.
        ++ bash [
          "nix eval"
          "nix build"
          "nix flake show"
          "nix flake metadata"
          "nix flake check"
          "nix flake update"
          "nix log"
          "nix path-info"
          "nix why-depends"
          "nix search"
          "nix fmt"
          "nix-store --query"
          "nix-store -q"
        ]
        # Read-only GitHub
        ++ bash [
          "gh pr view"
          "gh pr list"
          "gh pr diff"
          "gh pr checks"
          "gh issue view"
          "gh issue list"
          "gh repo view"
          "gh run view"
          "gh run list"
          "gh search"
          "gh auth status"
        ]
        ++ [
          # Regenerates flake.nix (see CLAUDE.md); exact match, no arguments
          "Bash(nix run .#write-flake)"
          "WebSearch"
        ];

      # Always ask, even where an allow rule or the sandbox's auto-allow would
      # let them run (ask beats allow): git commands that reach the network,
      # or that drop uncommitted work the reflog cannot bring back.
      ask = bash [
        "git push"
        "git pull"
        "git fetch"
        "git checkout"
        "git restore"
        "git reset"
        "git clean"
        "git stash drop"
        "git stash clear"
      ];
    };
  };
}
