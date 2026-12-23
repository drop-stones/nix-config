# Jump to a ghq repository picked with fzf (Ctrl+]; Ctrl+G is zellij's)
_: {
  programs.fish = {
    functions.ghq-cd = ''
      set -l root (ghq root)
      set -l repo (ghq list | fzf --no-multi --scheme=path \
        --preview "eza --tree --level=2 --color=always --icons $root/{}")
      and cd $root/$repo
      commandline -f repaint
    '';

    interactiveShellInit = ''
      bind -M default ctrl-] ghq-cd
      bind -M insert ctrl-] ghq-cd
    '';
  };
}
