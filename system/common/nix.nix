_: {
  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # flakes only: drop legacy channels
    channel.enable = false;

    # periodically hard-link identical files in the store
    optimise.automatic = true;
  };
}
