# tart-nixos

I run NixOS in Tart VMs on my Mac. This project builds custom NixOS images compatible with Apple Virtualization framework.

## Quick start

```bash
# Enter dev environment
direnv allow  # or: nix develop

# Build image and create VM
just

# Run the VM
tart run nixos
```

## Accessing the VM

| Method | Command |
|--------|---------|
| GUI | `tart run nixos` - shows framebuffer console |
| SSH | `ssh admin@$(tart ip nixos)` with password `admin` |
| Serial | `tart run nixos --serial` |

## Project structure

```
justfile               # Build and run commands
flake.nix              # Build output + dev environment
nixos/tart.nix         # NixOS configuration for the VM
docs/build-plan.md     # Research notes
docs/implementation-notes.md  # Debug history
```

## How it works

Uses `nixos-generators` with `raw-efi` format to build a bootable disk image:
- GRUB EFI bootloader (installed as removable for compatibility)
- Virtio drivers for Apple Virtualization (gpu, blk, net, balloon, virtiofs)
- Console output to both framebuffer (tty1) and serial (hvc0)

The image is built on a Linux builder (configured in nix-darwin) since you can't build aarch64-linux on darwin directly.

## Customizing the VM

Edit `nixos/tart.nix`:

```nix
# Add packages
environment.systemPackages = with pkgs; [
  vim htop curl
  git  # add more here
];

# Add your SSH key (recommended)
users.users.admin.openssh.authorizedKeys.keys = [
  "ssh-ed25519 AAAA..."
];
```

Then rebuild and recreate the VM:

```bash
just
```

## Key settings for Apple Virtualization

| Setting | Purpose |
|---------|---------|
| `boot.loader.grub.efiInstallAsRemovable` | EFI boot at standard path |
| `boot.initrd.kernelModules = ["virtio_gpu"]` | Early GPU load for framebuffer |
| `console=tty1` | Output to Tart GUI window |
| `console=hvc0` | Output to serial (`--serial` flag) |
| `qemu-guest.nix` profile | Virtio driver defaults |

## Requirements

- macOS with Apple Silicon
- Nix with flakes enabled
- A linux-builder configured for aarch64-linux builds
