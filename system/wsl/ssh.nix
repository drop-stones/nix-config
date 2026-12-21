{ lib, ... }:
{
  # Let Linux-side ssh (and tools that call it directly, e.g. Nix's Git LFS
  # fetcher) use the Windows 1Password SSH agent via wsl2-ssh-agent
  wsl.ssh-agent.enable = true;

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
}
