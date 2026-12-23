{ host, ... }:
{
  # nh: Nix helper with build progress, diffs, and smarter garbage collection
  programs.nh = {
    enable = true;
    # default flake for `nh os switch` when run outside the repository
    flake = "${host.user.homeDirectory}/ghq/github.com/drop-stones/nix-config";

    # periodic GC: keep the last 5 generations and anything from the last 14 days
    clean = {
      enable = true;
      extraArgs = "--keep 5 --keep-since 14d";
    };
  };
}
