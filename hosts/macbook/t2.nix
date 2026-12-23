# Apple T2 support (MacBookPro16,2): patched kernel, audio, Wi-Fi/Bluetooth
# firmware and Touch Bar. See https://wiki.t2linux.org/
{ nixos-hardware, ... }:
{
  imports = [ nixos-hardware.nixosModules.apple-t2 ];

  # Fetches a macOS Recovery image from Apple at build time and extracts the
  # Broadcom Wi-Fi/Bluetooth firmware from it
  hardware.apple-t2.firmware.enable = true;

  # Touch Bar via tiny-dfr (function/media keys)
  hardware.apple.touchBar.enable = true;

  # wpa_supplicant 2.11 breaks Wi-Fi on Broadcom chips
  networking.networkmanager.wifi.backend = "iwd";
}
