# Implementation notes

## What was built

### Files created

1. **nixos/tart.nix** - NixOS configuration for Tart VMs:
   - GRUB EFI bootloader with `efiInstallAsRemovable = true`
   - Virtio kernel modules (virtio_pci, virtio_blk, virtio_net, virtio_gpu, virtiofs)
   - Console output via `console=hvc0`
   - Admin user with password "admin", passwordless sudo
   - SSH enabled

2. **flake.nix** - Updated with:
   - nixos-generators input (follows nixpkgs nixos-24.11)
   - `packages.aarch64-linux.nixos-image` output using `raw-efi` format

3. **.github/workflows/build.yml** - CI workflow:
   - Uses QEMU for aarch64 emulation on x86_64 runners
   - Builds the image and uploads as artifact

### Build verified

- Build succeeded using local Linux builder (`ssh-ng://builder@linux-builder`)
- Output: `result/nixos.img` (4.5GB raw disk with GPT + EFI)
- Disk structure verified:
  - Partition 1: ESP (FAT16) with GRUB and kernel at `/EFI/BOOT/BOOTAA64.EFI`
  - Partition 2: ext4 root filesystem

## Current issue

**Problem**: `tart run nixos-test` shows no GUI window and nothing happens.

### What was tried

1. Created VM with `tart create --linux nixos-test`
2. Copied image: `cp result/nixos.img ~/.tart/vms/nixos-test/disk.img`
3. `tart run nixos-test` - no window appears
4. `tart run nixos-test --serial` - opens PTY but no output
5. `tart run nixos-test --no-graphics` - times out with no output
6. VM shows as "running" in `tart list` but `tart ip` returns no IP

### Disk verification

The EFI partition contents are correct:
- `/EFI/BOOT/BOOTAA64.EFI` exists (GRUB)
- `/grub/grub.cfg` has correct menu entries
- Kernel and initrd present in `/kernels/`

### Possible causes to investigate

1. **GRUB timeout=0** in config may cause issues
2. **Console mismatch** - config has `console=ttyS0 console=hvc0`, Apple Virtualization may need different
3. **Display driver** - may need specific virtio-gpu config
4. **Tart quirk** - the GUI window not appearing is unusual, might be macOS-level issue

## Commands for debugging

```bash
# Recreate VM
tart delete nixos-test
tart create --linux nixos-test
cp result/nixos.img ~/.tart/vms/nixos-test/disk.img

# Try running
tart run nixos-test

# Check status
tart list

# Mount disk to inspect
hdiutil attach -nomount ~/.tart/vms/nixos-test/disk.img
# Then mount the EFI partition and check contents
```

## Next steps to try

1. Check if Tart GUI works at all with a known-good Linux image
2. Try building with different kernel parameters
3. Check macOS Console.app for virtualization errors
4. Try `tart run` from a fresh terminal/session
