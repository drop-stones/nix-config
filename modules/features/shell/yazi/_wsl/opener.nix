_: {
  # yazi's default openers ($EDITOR and xdg-open) nearly work on WSL. These
  # replace only the ones that do not; the [open] rules stay the defaults.
  programs.yazi.settings.opener = {
    # Under /mnt/*, nvim is nvim.exe (see wslexe), which cannot open the
    # absolute Linux path yazi passes. A path relative to the working directory
    # works for both.
    edit = [
      {
        run = ''nvim "$(realpath --no-symlinks --relative-to=. %s1)"'';
        desc = "Edit";
        block = true;
      }
    ];
    # The default plus `orphan`: explorer.exe, which xdg-open runs, exits with
    # an error even on success, and yazi would report a failed task
    open = [
      {
        run = "xdg-open %s1";
        desc = "Open";
        orphan = true;
      }
    ];
    # xdg-open can only open the directory, not select the file in it
    reveal = [
      {
        run = ''explorer.exe /select,"$(wslpath -w %s1)"'';
        desc = "Reveal";
        orphan = true;
      }
    ];
  };
}
