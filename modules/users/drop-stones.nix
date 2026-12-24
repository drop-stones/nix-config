# drop-stones: the user on every host
{ den, ... }:
{
  den.users.drop-stones = {
    classes = [
      "user"
      "homeManager"
    ];
    # Profile picture (AccountsService)
    icon = ./drop-stones.jpg;
  };

  den.aspects.drop-stones = {
    # Account (isNormalUser, home) and Home Manager's username/homeDirectory
    includes = [ den.batteries.define-user ];

    user.extraGroups = [ "wheel" ];

    homeManager =
      { host, ... }:
      {
        # Pinned on purpose: the release Home Manager was first used with.
        # Never bump it on upgrades.
        home.stateVersion = "26.05";

        programs.git = {
          enable = true;
          settings = {
            # Git identity
            user = {
              name = "drop-stones";
              email = "s2h6i8z1u7k8u7@gmail.com";
              signingKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOlftWsuO8svvievtqfCj6civRTSU+DCqThc23AGbWtp";
            };

            # Git commit signing (SSH via 1Password); on WSL the signer is the
            # Windows 1Password executable, through its wslexe wrapper
            commit.gpgsign = true;
            gpg.format = "ssh";
            "gpg \"ssh\"".program = if host.wsl.enable then "op-ssh-sign-wsl" else "op-ssh-sign";
          };
        };
      };
  };
}
