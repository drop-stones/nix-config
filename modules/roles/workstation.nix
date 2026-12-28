# Workstation: a machine with a graphical desktop that a person sits at
{ den, ... }:
{
  den.aspects.workstation.includes = with den.aspects; [
    # desktop
    accountsservice
    niri
    dms
    fcitx5
    fonts
    theme
    xwayland-satellite
    networkmanager
    bluetooth
    audio
    power

    # apps
    den.aspects."1password"
    alacritty
    bambu-studio
    chatgpt
    firefox
    flatpak
  ];
}
