# MacBook Installation (MacBook Pro 13" 2020, T2)

Installs NixOS over the whole disk, macOS included. T2 support comes from
the [nixos-hardware `apple/t2`](https://github.com/NixOS/nixos-hardware/tree/master/apple/t2)
module; see the [t2linux wiki](https://wiki.t2linux.org/) for background.

## Prerequisites

- A USB drive (>2 GB) and a USB-C adapter for it
- Network during installation: a USB-C Ethernet adapter or USB tethering
  (Wi-Fi needs extra steps on the live system)
- The `nixos` desktop host, to build the patched kernel ahead of time

## Step 1: Prepare macOS (before wiping)

1. Back up your data.
2. Optional insurance: the Wi-Fi/Bluetooth firmware is fetched from Apple at
   build time (`hardware.apple-t2.firmware.enable`). If Apple ever removes
   that image, the [t2linux firmware script](https://wiki.t2linux.org/guides/wifi-bluetooth/)
   run on macOS saves a copy you can fall back to. Keep it off the Mac.
3. Boot into Recovery (hold Cmd+R), open Utilities > Startup Security Utility
   and set:
   - Secure Boot: **No Security**
   - Allowed Boot Media: **Allow booting from external or removable media**

## Step 2: Create the installer USB

Download the `t2-iso-minimal` parts from the
[nixos-t2-iso releases](https://github.com/t2linux/nixos-t2-iso/releases),
join them and write the image:

```bash
cat t2-iso-minimal.iso-part-* > t2-iso-minimal.iso
sudo dd if=t2-iso-minimal.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

## Step 3: Boot the installer

Hold Option at power-on and choose the orange **EFI Boot** entry (try the
rightmost one if there are two). The internal keyboard and trackpad work on
this ISO. Connect the network adapter, then check with `ping nixos.org`.

## Step 4: Partition the disk

This erases the whole disk, macOS included:

```bash
sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode zap_create_mount \
  --flake github:drop-stones/nix-config#macbook
```

## Step 5: Generate hardware-configuration.nix

```bash
sudo nixos-generate-config --no-filesystems --root /mnt
cat /mnt/etc/nixos/hardware-configuration.nix
```

Copy the output into `hosts/macbook/hardware-configuration.nix`, then
commit and push it from the desktop.

## Step 6: Prebuild the system on the desktop

The patched kernel is not in any binary cache matching this flake's nixpkgs,
and building it on the MacBook takes hours. Build it on the desktop at the
pushed commit and copy it over:

```bash
# On the MacBook (live system): allow root SSH for the copy
sudo passwd root
ip addr

# On the desktop
nix build --print-out-paths github:drop-stones/nix-config#nixosConfigurations.macbook.config.system.build.toplevel
nix copy --to ssh-ng://root@<macbook-ip> <store path printed above>
```

Skipping this step works too; `nixos-install` then builds the kernel
locally.

## Step 7: Install

```bash
sudo nixos-install --no-write-lock-file --flake github:drop-stones/nix-config#macbook
```

## Step 8: Post-install

Set the user password and reboot:

```bash
nixos-enter --root /mnt -c 'passwd drop-stones'
reboot
```

Optionally, set Allowed Boot Media back to **Disallow booting from external
or removable media** in Startup Security Utility. Secure Boot must stay at
**No Security**.

## Step 9: Configure Apps

### 1Password

See [modules/system/apps/1password/common/README.md](../../modules/system/apps/1password/common/README.md)
for the manual GUI settings that must be enabled after first launch.
