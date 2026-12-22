_: {
  # register commands for all fish processes (including non-interactive
  # contexts such as `just` recipes and Tide's background subshells).
  # Commands that always run the Windows build are plain symlinks instead
  # (home/wsl/windows-exes.nix), so every process can find them.
  programs.fish.shellInit = ''
    # wslwrap.fish
    ## auto
    wslwrap register bat
    wslwrap register eza
    wslwrap register fd --path-separator=/
    wslwrap register git
    wslwrap register lazygit
    wslwrap register nvim
    wslwrap register rg
  '';
}
