# AccountsService: user profiles for the greeter and lock screen, with each
# user's icon (the `icon` attribute of a den user, if set)
{ lib, ... }:
{
  den.aspects.accountsservice.nixos =
    { pkgs, user, ... }:
    let
      name = user.userName;
      userConfig = pkgs.writeText "accountsservice-user-${name}" ''
        [User]
        Icon=/var/lib/AccountsService/icons/${name}
      '';
    in
    {
      services.accounts-daemon.enable = true;

      systemd.tmpfiles.rules = [
        "d /var/lib/AccountsService/users 0700 root root -"
        "C+ /var/lib/AccountsService/users/${name} 0600 root root - ${userConfig}"
      ]
      ++ lib.optionals (user ? icon) [
        "d /var/lib/AccountsService/icons 0755 root root -"
        "L+ /var/lib/AccountsService/icons/${name} - - - - ${user.icon}"
      ];
    };
}
