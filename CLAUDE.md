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
flake.nix              # nixos-generators build + dev shell
nixos/tart.nix         # Minimal base: bootloader, drivers, SSH
nixos/user-config.nix  # Your packages and settings
justfile               # Build and VM management commands
```

## How it works

**Two-layer configuration:**
1. **Base image** (`tart.nix`): Minimal bootable system - builds fast
2. **User config** (`user-config.nix`): Your packages - installed inside VM

**Build process:**
- `just` builds minimal image with `nixos-generators` (raw-efi format)
- Both config files are baked into `/etc/nixos/` in the image
- SSH into VM and run `sudo nixos-rebuild switch` to install user packages

**Why this approach:**
- Base image builds fast (no package installation)
- User config changes don't require image rebuild
- Experiment inside VM, commit user-config.nix when happy

## Customizing the VM

**Add packages and settings:**
1. Edit `nixos/user-config.nix` (git-tracked)
2. Rebuild base image: `just` (fast, doesn't install packages yet)
3. SSH into VM: `ssh admin@$(tart ip nixos)`
4. Apply user config: `sudo nixos-rebuild switch`

**Modify base system:**
Edit `nixos/tart.nix` for:
- SSH keys: `users.users.admin.openssh.authorizedKeys.keys`
- Hostname, boot settings, drivers
- Anything needed before first boot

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
- Minimal set tailored for Apple Virtualization (not QEMU)
- Essential modules only: virtio_pci (transport), virtio_blk (disk), virtio_net (network), virtio_gpu (framebuffer)
- No qemu-guest.nix - explicit module list documents exactly what's needed
