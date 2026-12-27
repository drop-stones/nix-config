# `cd ` + Ctrl+T: pick from zoxide's directories, or ghq's repositories (Ctrl+S)
_: {
  programs.television = {
    # Unlike tv's own zoxide channel, which opens a new shell, Enter only
    # prints the path, so that `cd` runs in the current shell
    channels.zoxide = {
      metadata = {
        name = "zoxide";
        description = "Directories from zoxide, or repositories from ghq";
        requirements = [
          "zoxide"
          "ghq"
        ];
      };
      source = {
        command = [
          {
            name = "zoxide";
            run = "zoxide query -l";
          }
          {
            name = "ghq";
            run = "ghq list -p";
          }
        ];
        no_sort = true;
        frecency = false;
      };
      preview.command = "eza --tree --level=2 --color=always --icons=always '{}'";
    };

    # tv 0.15.9 replaces its default triggers with these instead of merging
    # them, so this copies the defaults and moves `cd` (an alias of `z`) to zoxide
    settings.shell_integration.channel_triggers = {
      zoxide = [
        "cd"
        "z"
      ];
      dirs = [
        "ls"
        "rmdir"
      ];
      alias = [
        "alias"
        "unalias"
      ];
      env = [
        "export"
        "unset"
      ];
      files = [
        "cat"
        "less"
        "head"
        "tail"
        "vim"
        "nano"
        "bat"
        "cp"
        "mv"
        "rm"
        "touch"
        "chmod"
        "chown"
        "ln"
        "tar"
        "zip"
        "unzip"
        "gzip"
        "gunzip"
        "xz"
      ];
      git-diff = [
        "git add"
        "git restore"
      ];
      git-branch = [
        "git checkout"
        "git branch"
        "git merge"
        "git rebase"
        "git pull"
        "git push"
        "git switch"
      ];
      git-log = [
        "git log"
        "git show"
      ];
      docker-images = [ "docker run" ];
      git-repos = [
        "nvim"
        "code"
        "hx"
        "git clone"
      ];
    };
  };
}
