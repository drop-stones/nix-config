# macbook: MacBook Pro 13" 2020 (MacBookPro16,2: Intel, T2)
{ den, inputs, ... }:
{
  # Hardware quirks (Apple T2)
  flake-file.inputs.nixos-hardware = {
    url = "github:NixOS/nixos-hardware";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.hosts.x86_64-linux.macbook.users.drop-stones = { };

  den.aspects.macbook = {
    includes = with den.aspects; [
      base
      bare-metal
      workstation
      gaming
    ];

    nixos = {
      imports = [
        ./_hardware-configuration.nix
        # Apple T2 support: patched kernel, audio, Wi-Fi/Bluetooth firmware
        # and Touch Bar. See https://wiki.t2linux.org/
        inputs.nixos-hardware.nixosModules.apple-t2
      ];

      disko.devices.disk.main.device = "/dev/nvme0n1";

      # Fetches a macOS Recovery image from Apple at build time and extracts the
      # Broadcom Wi-Fi/Bluetooth firmware from it
      hardware.apple-t2.firmware.enable = true;

      # Touch Bar via tiny-dfr (function/media keys)
      hardware.apple.touchBar = {
        enable = true;
        # Show the media keys (brightness, volume, playback); hold Fn for
        # F1-F12
        settings.MediaLayerDefault = true;
      };

      # Mac keyboard to PC order: Caps Lock acts as Ctrl, and Option/Command
      # become Super/Alt. niri reads these through systemd-localed.
      services.xserver.xkb.options = "ctrl:nocaps,altwin:swap_alt_win";
      console.useXkbConfig = true;

      # Intel thermal management: throttles before the firmware has to
      services.thermald.enable = true;
      # wpa_supplicant 2.11 breaks Wi-Fi on Broadcom chips
      networking.networkmanager.wifi.backend = "iwd";

      # The release this machine was first installed with. Never bump it on
      # upgrades: it pins defaults of stateful data, not the package set.
      system.stateVersion = "26.05";
    };

    homeManager =
      { lib, options, ... }:
      {
        # Small screen: open new windows as full-width columns; Mod+F
        # restores the default column width
        xdg.configFile."niri/config.kdl".text = lib.mkAfter ''
          window-rule {
              open-maximized true
          }
        '';

        # tiny-dfr dims the Touch Bar when idle and lights it up again on
        # input, and DMS shows its brightness OSD for any backlight that
        # changes. Hide the Touch Bar backlight from DMS; tiny-dfr already
        # follows the screen brightness.
        programs.dank-material-shell.package =
          options.programs.dank-material-shell.package.default.overrideAttrs
            (old: {
              postInstall = old.postInstall + ''
                substituteInPlace $out/share/quickshell/dms/Services/BrightnessService.qml \
                  --replace-fail \
                    'if (device.class === "leds") {' \
                    'if (device.class === "leds" || device.id === "backlight:appletb_backlight") {' \
                  --replace-fail \
                    'const newMaxCache = Object.assign({}, deviceMaxCache);' \
                    'state = Object.assign({}, state, { "devices": state.devices.filter(d => d.id !== "backlight:appletb_backlight") });
                const newMaxCache = Object.assign({}, deviceMaxCache);'
              '';
            });
      };
  };
}
