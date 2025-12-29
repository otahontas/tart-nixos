# tart-nixos

Fully functional NixOS VM builder for Tart (Apple Virtualization framework on macOS).

## Quick reference

```bash
# Build image and create/recreate VM
just

# Run the VM
tart run nixos

# SSH into running VM
ssh admin@$(tart ip nixos)  # password: admin
```

## Project structure

```
flake.nix           # nixos-generators build + dev shell
nixos/tart.nix      # NixOS configuration for the VM
justfile            # Build and VM management commands
```

## How it works

- Uses `nixos-generators` with `raw-efi` format to create bootable disk image
- Builds on aarch64-linux (requires linux-builder configured in nix-darwin)
- Produces 4.4GB image with GRUB EFI bootloader and virtio drivers
- `just` command handles: build → delete old VM → create new → attach disk

## Customizing the VM

Edit `nixos/tart.nix` to:
- Add packages to `environment.systemPackages`
- Add SSH keys to `users.users.admin.openssh.authorizedKeys.keys`
- Change hostname, networking, services, etc.

Then rebuild: `just`

## Key technical details

**Why raw-efi format:**
- Apple Virtualization requires EFI boot
- GRUB installed as removable (`efiInstallAsRemovable = true`) for compatibility
- Raw disk format works directly with `tart set --disk`

**Console setup:**
- `console=tty1` → framebuffer output (GUI window)
- `console=hvc0` → serial console (`tart run --serial`)
- `virtio_gpu` loaded early in initrd for framebuffer

**Virtio drivers:**
- qemu-guest.nix profile provides base virtio support
- Explicitly includes: pci, blk, net, balloon, virtiofs, gpu
