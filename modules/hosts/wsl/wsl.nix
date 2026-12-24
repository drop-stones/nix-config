# wsl: NixOS on WSL2 (den's wsl battery imports NixOS-WSL)
{
  den,
  inputs,
  lib,
  ...
}:
{
  # NixOS-WSL, imported by den's wsl battery
  flake-file.inputs.nixos-wsl = {
    url = "github:nix-community/NixOS-WSL/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.hosts.x86_64-linux.wsl = {
    wsl.enable = true;
    users.drop-stones = { };
  };

  den.aspects.wsl = {
    includes = [ den.aspects.base ];

    nixos =
      { user, ... }:
      {
        wsl = {
          defaultUser = user.userName;

          # exclude Windows PATH in WSL PATH
          interop.includePath = false;
          wslConf.interop.appendWindowsPath = false;

          # Let Linux-side ssh (and tools that call it directly, e.g. Nix's Git LFS
          # fetcher) use the Windows 1Password SSH agent via wsl2-ssh-agent
          ssh-agent.enable = true;
        };

        # wsl2-ssh-agent exits with status 0 after three timed-out requests (e.g. a
        # 1Password approval left unanswered for 10s), so on-failure never restarts it
        systemd.user.services.wsl2-ssh-agent.serviceConfig = {
          Restart = lib.mkForce "always";
          RestartSec = 1;
        };

        # Linux-side ssh has no known_hosts of its own; non-interactive tools
        # cannot answer the host key prompt.
        programs.ssh.knownHosts."github.com" = {
          hostNames = [ "github.com" ];
          publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
        };

        # Transitional: wslexe's module (home/wsl/wslexe) takes the wslexe
        # flake input as an argument
        home-manager.extraSpecialArgs = lib.optionalAttrs (inputs ? wslexe) {
          inherit (inputs) wslexe;
        };

        # The release this machine was first installed with. Never bump it on
        # upgrades: it pins defaults of stateful data, not the package set.
        system.stateVersion = "26.05";
      };

    homeManager =
      { pkgs, ... }:
      {
        imports = [ ../../../home/wsl/wslexe ];

        home.packages = [
          # wl-clipboard: Command-line copy/paste utilities for Wayland
          pkgs.wl-clipboard
          # xdg-open detects WSL and opens files with explorer.exe and URLs with
          # rundll32.exe (both provided by wslexe)
          pkgs.xdg-utils
        ];

        # Forwarded to Windows processes for smart-splits-wsl.nvim
        # (nvim.exe <-> WSL zellij pane navigation).
        home.sessionVariables.WSLENV = lib.concatStringsSep ":" [
          "WSL_DISTRO_NAME/w"
          "ZELLIJ/w"
          "ZELLIJ_SESSION_NAME/w"
        ];
      };
  };
}
