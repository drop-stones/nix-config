_: {
  # fish: The user-friendly command line shell
  programs.fish = {
    enable = true;

    # Translate NixOS's bash init scripts to fish at build time, instead of
    # running them through bash (foreign-env) on every start: ~27 ms each
    useBabelfish = true;
  };
}
