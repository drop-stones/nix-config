{ pkgs-unstable, host, ... }:
{
  # 1Password: Multi-platform password manager
  programs._1password-gui = {
    enable = true;
    # Follow new releases (Muse integration requires 8.12.42+), which stable does not get
    package = pkgs-unstable._1password-gui;
    # Allow the user to use 1Password's OS integration (SSH agent, browser extension).
    polkitPolicyOwners = [ host.user.username ];
  };
}
