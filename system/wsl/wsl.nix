{
  host,
  nixos-wsl,
  ...
}:
{
  imports = [
    nixos-wsl.nixosModules.default
  ];

  wsl = {
    enable = true;
    defaultUser = host.user.username;

    # exclude Windows PATH in WSL PATH
    interop = {
      includePath = false;
    };
    wslConf.interop = {
      appendWindowsPath = false;
    };
  };

  # Pinned on purpose; see system/nixos/system.nix.
  system.stateVersion = "26.05";
}
