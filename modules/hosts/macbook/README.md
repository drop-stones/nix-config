# MacBook Installation (MacBook Pro 13" 2020, T2)

Installs NixOS over the whole disk, macOS included. T2 support comes from
the [nixos-hardware `apple/t2`](https://github.com/NixOS/nixos-hardware/tree/master/apple/t2)
module; see the [t2linux wiki](https://wiki.t2linux.org/) for background.

## Prerequisites

- A USB drive (>2 GB) and a USB-C adapter for it
- Network during installation: a USB-C Ethernet adapter or USB tethering
  from an Android phone (Wi-Fi needs extra steps on the live system)
- The `desktop` host on the same LAN, to serve the prebuilt system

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

Download `nixos-t2-iso-minimal.iso` from the latest
[nixos-t2-iso release](https://github.com/t2linux/nixos-t2-iso/releases)
and write it to the USB drive (check `/dev/sdX` with `lsblk`):

```bash
gh release download -R t2linux/nixos-t2-iso -p 'nixos-t2-iso-minimal.iso'
sudo dd if=nixos-t2-iso-minimal.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

## Step 3: Boot the installer

Hold Option at power-on and choose the orange **EFI Boot** entry (try the
rightmost one if there are two). The internal keyboard and trackpad work on
this ISO. Connect the network adapter or turn on USB tethering on the
phone, then check with `ping nixos.org`.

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

Copy the module lists into `modules/hosts/macbook/_hardware-configuration.nix`,
then commit and push it from the desktop.

## Step 6: Serve the system from the desktop

The patched kernel is not in any binary cache matching this flake's nixpkgs,
and building it on the MacBook takes hours. Build the whole system on the
desktop at the pushed commit and serve its store as a temporary binary
cache. The MacBook fetches from it, so this works behind USB tethering too,
as long as the phone is on the home Wi-Fi.

```bash
# On the desktop
nix build --no-link github:drop-stones/nix-config#nixosConfigurations.macbook.config.system.build.toplevel
(umask 077; nix key generate-secret --key-name desktop-install-1 > /tmp/cache.sec)
nix key convert-secret-to-public < /tmp/cache.sec   # note the public key
NIX_SECRET_KEY_FILE=/tmp/cache.sec nix run nixpkgs#nix-serve-ng -- --port 5000 --priority 10

# On the desktop, in another terminal: open the port to the LAN
sudo iptables -I nixos-fw -p tcp -s 192.168.0.0/24 --dport 5000 -j nixos-fw-accept

# On the MacBook: check that the cache is reachable
curl http://<desktop-ip>:5000/nix-cache-info
```

Skipping this step works too; `nixos-install` then builds the kernel
locally and downloads the rest (about 15 GiB) from cache.nixos.org.

## Step 7: Install

```bash
sudo nixos-install --no-write-lock-file \
  --flake github:drop-stones/nix-config#macbook \
  --option extra-substituters http://<desktop-ip>:5000 \
  --option extra-trusted-public-keys <public key from Step 6>
```

Paths should be copied from the desktop; if `linux-t2` starts building,
the cache is not being used. Set the root password when asked.

Afterwards, stop `nix-serve`, delete `/tmp/cache.sec` and close the port:

```bash
sudo iptables -D nixos-fw -p tcp -s 192.168.0.0/24 --dport 5000 -j nixos-fw-accept
```

## Step 8: Post-install

Set the user password and reboot:

```bash
sudo nixos-enter --root /mnt -c 'passwd drop-stones'
sudo reboot
```

Remove the USB drive while it restarts. The built-in Wi-Fi works on the
installed system.

Optionally, set Allowed Boot Media back to **Disallow booting from external
or removable media** in Startup Security Utility. Secure Boot must stay at
**No Security**.

## Step 9: Configure Apps

### 1Password

See [modules/features/apps/1password/README.md](../../features/apps/1password/README.md)
for the manual GUI settings that must be enabled after first launch.
