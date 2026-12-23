_: {
  # Use delta as the diff renderer so lazygit matches git's diff output.
  # delta inherits the [delta] options (theme, side-by-side, ...) from gitconfig.
  programs.lazygit.settings.git.diffRenderers = [
    {
      colorArg = "always";
      command = "delta --paging=never";
    }
  ];
}
