_: {
  # WSL-only openers. yazi runs an opener with its cwd set to the browsed
  # directory, and nvim and explorer are wslexe wrappers on PATH:
  #
  #   nvim      -> onWindowsFs => Linux nvim on the WSL fs, nvim.exe under /mnt/*
  #   explorer.exe -> always   => explorer.exe
  #
  # edit passes only the basename: wslexe picks the binary by cwd, and the
  # file lives in that same cwd, so the bare name resolves for both the Linux
  # nvim and nvim.exe (whose Windows cwd is the translated /mnt path). This
  # avoids any /mnt branch or wslpath call for editing.
  #
  # explorer.exe always wants a Windows path, so open/reveal convert with
  # `wslpath -w` (a WSL-fs path becomes a \\wsl.localhost UNC, which Windows
  # opens fine).
  #
  # No [open] rules are overridden: yazi's defaults send text to `edit` and
  # everything else (including *.exe, which explorer launches) to `open`. Use
  # `O` to pick an opener interactively when the default isn't wanted.
  programs.yazi.settings = {
    opener = {
      edit = [
        {
          run = ''nvim "$(basename "$1")"'';
          desc = "Edit";
          block = true;
        }
      ];
      open = [
        {
          run = ''explorer.exe "$(wslpath -w "$1")"'';
          desc = "Open in default program";
          orphan = true;
        }
      ];
      reveal = [
        {
          run = ''explorer.exe /select,"$(wslpath -w "$1")"'';
          desc = "Reveal";
          orphan = true;
        }
      ];
    };
  };
}
