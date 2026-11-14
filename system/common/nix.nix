_: {
  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # periodically hard-link identical files in the store
    optimise.automatic = true;
  };
}
