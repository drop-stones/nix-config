{ pkgs, ... }:
{
  # difftastic: structural diff that compares syntax trees, not lines. delta
  # stays git's pager (line hunks match staging); these aliases switch to
  # difftastic when reformatting or nesting changes make line diffs noisy.
  # Its output is not a patch, so it is never git's default diff.
  home.packages = [ pkgs.difftastic ];

  programs.git.settings.alias = {
    dft = "-c diff.external=difft diff";
    dlog = "-c diff.external=difft log -p --ext-diff";
    dshow = "-c diff.external=difft show --ext-diff";
  };
}
