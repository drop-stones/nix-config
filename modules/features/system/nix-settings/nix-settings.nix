# Nix itself: flakes, no channels, store optimisation
{
  den.aspects.nix-settings.nixos = {
    nix = {
      settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      # flakes only: drop legacy channels
      channel.enable = false;

      # periodically hard-link identical files in the store
      optimise.automatic = true;

      # Builds only use CPU and disk time nothing else wants, so they don't
      # slow down interactive work (e.g. hazkey's neural conversion)
      daemonCPUSchedPolicy = "idle";
      daemonIOSchedClass = "idle";
    };
  };
}
