{ pkgs, ... }:
{
  # git-absorb: turn staged changes into fixup! commits for the commits they fix
  # (`git absorb -r` also autosquashes them; undo with `git reset --soft PRE_ABSORB_HEAD`)
  home.packages = [ pkgs.git-absorb ];
}
