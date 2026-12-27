{ inputs, ... }:
{
  den.aspects.ssh = {
    # Pin host keys so that ssh never asks to confirm them: non-interactive
    # tools (e.g. Nix fetchers) cannot answer the prompt.
    nixos.programs.ssh.knownHosts."github.com".publicKey =
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";

    homeManager.imports = [ (inputs.import-tree ./_homeManager) ];
  };
}
