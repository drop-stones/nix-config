_: {
  # nix-hazkey: fcitx5-hazkey packaged for NixOS
  services.hazkey.enable = true;

  # Zenzai runs a neural model on the CPU for every keystroke. Give it 10x
  # the default weight over its siblings in app.slice (terminals, so builds
  # such as cargo) so conversion stays responsive under full CPU load.
  systemd.user.services.hazkey-server.Service.CPUWeight = 1000;
}
