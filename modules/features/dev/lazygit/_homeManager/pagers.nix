_: {
  # Diff renderers, cycled with `|`. delta comes first, so lazygit matches
  # git's diff output; it inherits the [delta] options (theme, side-by-side,
  # ...) from gitconfig. difftastic is there for noisy line diffs.
  programs.lazygit.settings.git.diffRenderers = [
    {
      colorArg = "always";
      command = "delta --paging=never";
    }
    {
      type = "extDiff";
      command = "difft --color=always --background={{colorScheme}} --context={{diffContext}}";
    }
  ];
}
