# Build plan: NixOS images for Tart

## Research summary

### Tart requirements
- **Disk format**: Raw (default) or ASIF (Apple Sparse Image Format, macOS 13+ only)
- **Boot method**: UEFI via VZEFIBootLoader
- **Architecture**: aarch64/arm64 only on Apple Silicon
- **VM creation**: `tart create --linux <name>` with raw disk image

### How linux-image-templates works
Cirrus Labs builds Linux images for Tart using this process:
1. Download cloud images (qcow2 format) from distro repos
2. Convert to raw: `qemu-img convert -f qcow2 -O raw`
3. Create cloud-init ISO with `mkisofs`
4. Create Tart VM: `tart create --linux <name>`
5. Configure with Packer + Ansible
6. Push to registry: `tart push`

### Apple Virtualization requirements
- Uses VZEFIBootLoader for UEFI boot (works with GRUB)
- Requires virtio drivers: `virtio_blk`, `virtio_pci`, `virtio_net`, `virtio_gpu`, `virtiofs`
- Raw disk images on APFS only
- Console: `console=hvc0` for serial output
- macOS 12.0+ required, 12.2+ for virtiofs

### nixos-generators formats
- `raw-efi`: Raw disk image with UEFI boot via GRUB - **best match**
- Uses `make-disk-image.nix` with EFI partitioning
- Boot partition at `/dev/disk/by-label/ESP` with vfat
- Need to add virtio modules to initrd

## Chosen approach

Use `nixos-generators` with custom NixOS configuration:
1. Build `raw-efi` format image for aarch64-linux
2. Add virtio kernel modules for Apple Virtualization
3. Import into Tart with `tart create --linux`

This is simpler than Packer-based approach since NixOS can build complete images directly.

## Build process

### Step 1: Create NixOS configuration

```nix
# tart.nix - minimal NixOS config for Tart
{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [
    "${modulesPath}/profiles/qemu-guest.nix"
  ];

  # Bootloader - GRUB with EFI
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  # Virtio modules for Apple Virtualization
  boot.initrd.availableKernelModules = [
    "virtio_pci"
    "virtio_blk"
    "virtio_net"
    "virtio_gpu"
    "virtio_balloon"
    "virtiofs"
  ];

  # Serial console for Tart
  boot.kernelParams = [ "console=hvc0" ];

  # Disk
  boot.growPartition = true;
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
    autoResize = true;
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/ESP";
    fsType = "vfat";
  };

  # Basic system
  networking.hostName = "nixos-tart";
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "admin";
  };

  # SSH for remote access
  services.openssh.enable = true;

  system.stateVersion = "24.11";
}
```

### Step 2: Build the image

**Option A: Using nixos-generators CLI**
```bash
# From a Linux machine (or cross-compile)
nix run github:nix-community/nixos-generators -- \
  -f raw-efi \
  -c ./tart.nix \
  --system aarch64-linux \
  -o result
```

**Option B: Flake-based build**
```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixos-generators, ... }: {
    packages.aarch64-linux.tart-image = nixos-generators.nixosGenerate {
      system = "aarch64-linux";
      format = "raw-efi";
      modules = [ ./tart.nix ];
    };
  };
}
```

Build with: `nix build .#tart-image`

### Step 3: Import into Tart

```bash
# Create Tart VM from raw image
tart create --linux nixos-tart
# This creates empty VM, need to replace disk

# Alternative: copy disk directly
# Find Tart VM location
VM_PATH="$HOME/.tart/vms/nixos-tart"
cp result/nixos.img "$VM_PATH/disk.img"
```

### Step 4: Run the VM

```bash
tart run nixos-tart
```

## Cross-compilation notes

Building aarch64-linux images from macOS requires:
- Remote builder (Linux machine with aarch64)
- Or: QEMU user-mode emulation via `boot.binfmt.emulatedSystems`
- Or: Build on aarch64-linux machine directly

Recommended: Use a Linux CI/CD system or remote builder.

## Unknowns / to investigate

1. **Disk attachment**: Need to verify how `tart create --linux` attaches disk images
   - May need to use Packer plugin instead for proper disk setup
   - Alternative: manually replace disk in `~/.tart/vms/<name>/`

2. **Console output**: May need to test `console=hvc0` vs `console=ttyS0`

3. **Networking**: Tart uses virtio-net, should work but needs testing

4. **Display**: Headless mode may need `--no-graphics` or specific config

## Alternative approach: Packer-based

If direct image import doesn't work well, use Packer with Tart plugin:

1. Build NixOS ISO with nixos-generators (`iso` format)
2. Use Packer's `from_iso` to boot and install
3. Automate installation with boot commands

This is more complex but gives full control over the process.

## Next steps

1. Create minimal `tart.nix` configuration
2. Add flake output for image building
3. Set up remote builder or cross-compilation
4. Test image creation and Tart import
5. Iterate on kernel modules and boot config as needed
