# tart-nixos

I run NixOS in Tart VMs on my Mac. This project builds custom NixOS images compatible with Apple Virtualization framework.

## Quick start

```bash
# Enter dev environment
direnv allow  # or: nix develop

# Rebuild everything from scratch
just

# Start the VM
just start

# Login via console (admin/admin)
# Inside VM: sudo nixos-rebuild switch
```

## Available commands

| Command | Purpose |
|---------|---------|
| `just` | Rebuild everything from scratch (don't start) |
| `just start` | Start the current VM instance |
| `just stop` | Stop the current VM instance |

## Accessing the VM

| Method | Command |
|--------|---------|
| GUI console | `just start` or `tart run nixos` |
| Serial console | `tart run nixos --serial` |

## Project structure

```
justfile               # Build and run commands
flake.nix              # Build output + dev environment
nixos/tart.nix         # Base system: bootloader, drivers
nixos/user-config.nix  # Your packages and settings
```

## How it works

**Two-layer configuration:**
1. **Base image** (`tart.nix`): Minimal bootable system - builds fast
2. **User config** (`user-config.nix`): Your packages - installed inside VM

Uses `nixos-generators` with `raw-efi` format to build a bootable disk image:
- GRUB EFI bootloader (installed as removable for compatibility)
- Minimal virtio drivers for Apple Virtualization: pci (transport), blk (disk), net (network), gpu (framebuffer)
- Console output to both framebuffer (tty1) and serial (hvc0)

The image is built on a Linux builder (configured in nix-darwin) since you can't build aarch64-linux on darwin directly.

**Why this approach:**
- Base image builds fast (no package installation during image build)
- User config changes don't require image rebuild - apply inside VM with `sudo nixos-rebuild switch`
- Experiment inside VM, commit user-config.nix when happy
- Console-based workflow (no SSH overhead)

## Customizing the VM

**Add packages and settings:**

Edit `nixos/user-config.nix`:

```nix
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git htop curl
    # add more packages here
  ];
}
```

Then either:
1. Rebuild image: `just`, start VM: `just start`, login and apply: `sudo nixos-rebuild switch`
2. Or edit directly in VM and apply: `sudo nixos-rebuild switch`

**Modify base system:**

Edit `nixos/tart.nix` for:

```nix
# Example: change hostname
networking.hostName = "my-nixos-vm";

# Example: add more base packages
environment.systemPackages = with pkgs; [
  neovim
  git  # add git to base image
];
```

Changes to tart.nix require rebuilding the image: `just`

## Key settings for Apple Virtualization

| Setting | Purpose |
|---------|---------|
| `boot.loader.grub.efiInstallAsRemovable` | EFI boot at standard path |
| `boot.initrd.availableKernelModules` | Essential virtio drivers: pci, blk, net |
| `boot.initrd.kernelModules = ["virtio_gpu"]` | Early GPU load for framebuffer |
| `console=tty1` | Output to Tart GUI window |
| `console=hvc0` | Output to serial (`--serial` flag) |

## Requirements

- macOS with Apple Silicon
- Nix with flakes enabled
- nix-darwin with `nix.linux-builder.enable = true` (for building aarch64-linux images)
