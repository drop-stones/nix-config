_: {
  # Sandbox Bash commands (bubblewrap on Linux) and run them without asking.
  programs.claude-code.settings.sandbox = {
    enabled = true;
    # Defaults to false since v2.1.324; ask rules still win over it
    autoAllowBashIfSandboxed = true;

    # nix fails in the sandbox: it opens .gitmodules of a git+file flake,
    # which the sandbox hides with an unreadable placeholder. Builds run in
    # the nix daemon, outside the sandbox anyway. Only matches when nix
    # starts the command (not after `cd ... &&`).
    excludedCommands = [ "nix *" ];

    filesystem.allowWrite = [ "~/.cache" ];

    network = {
      # Unix sockets stay closed: D-Bus reaches systemd and the keyring
      # (gh's token), ssh-agent signs as the user, and WSL runs Windows
      # executables through one. Commands that need them fail here and
      # retry outside the sandbox, where the permission rules decide.
      # Keep narrow: a command can send what it reads to any allowed host.
      # Others ask. nix needs none (it runs outside the sandbox).
      allowedDomains = [
        "github.com"
        "api.github.com"
      ];
    };
  };
}
