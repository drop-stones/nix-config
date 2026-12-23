# 1Password: password manager, SSH agent and Git commit signing.
# Manual GUI settings: see README.md.
{
  den.aspects."1password" = {
    nixos =
      { pkgs, user, ... }:
      {
        programs._1password.enable = true;
        programs._1password-gui = {
          enable = true;
          # Follow new releases (Muse integration requires 8.12.42+), which stable does not get
          package = pkgs.unstable._1password-gui;
          # Allow the user to use 1Password's OS integration (SSH agent, browser extension).
          polkitPolicyOwners = [ user.userName ];
        };
      };

    homeManager =
      {
        config,
        pkgs,
        osConfig,
        ...
      }:
      {
        home.packages = [ pkgs._1password-cli ];

        # SSH keys come from the 1Password agent
        programs.ssh.settings."*".IdentityAgent = "~/.1password/agent.sock";
        home.sessionVariables.SSH_AUTH_SOCK = "${config.home.homeDirectory}/.1password/agent.sock";

        # Start the GUI (tray) with the graphical session
        systemd.user.services."1password" = {
          Unit = {
            Description = "1Password GUI Client";
            PartOf = [ "graphical-session.target" ];
            After = [
              "graphical-session.target"
              "dbus.socket"
            ];
            Requires = [ "dbus.socket" ];
          };
          Service = {
            ExecStartPre = [
              # wait for network to be fully connected (for server sync)
              "${pkgs.networkmanager}/bin/nm-online -q -t 30"
              # wait until system tray (org.kde.StatusNotifierWatcher) is ready
              ''${pkgs.bash}/bin/bash -c "until ${pkgs.dbus}/bin/dbus-send --session --dest=org.freedesktop.DBus --type=method_call --print-reply /org/freedesktop/DBus org.freedesktop.DBus.ListNames | grep -q 'org.kde.StatusNotifierWatcher'; do sleep 0.2; done"''
              # wait 5 seconds for stability
              "${pkgs.coreutils}/bin/sleep 5"
            ];

            ExecStart = "${osConfig.programs._1password-gui.package}/bin/1password --silent";
          };
          Install = {
            WantedBy = [ "graphical-session.target" ];
          };
        };
      };
  };
}
