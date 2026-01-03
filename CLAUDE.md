# nix

Personal NixOS configuration with Tart VM builder for macOS (Apple Virtualization framework).

## Quick reference

**On macOS (building the image):**
```bash
# Build minimal base image
just

# Start VM
just start

# Stop VM
just stop
```

**Inside VM (first boot):**
```bash
# Login via Tart console (otahontas/otahontas)
git clone https://github.com/otahontas/nix.git ~/nix
cd ~/nix/nixos
sudo nixos-rebuild switch --flake .
```

**Inside VM (updating config):**
```bash
cd ~/nix/nixos
# Edit configuration.nix
sudo nixos-rebuild switch --flake .
```

## Project structure

```
flake.nix                 # nixos-generators build + dev shell (for macOS)
justfile                  # VM build and management commands (for macOS)
nixos/
  flake.nix               # NixOS system configuration
  flake.lock              # Locked nixpkgs version
  base.nix                # Minimal base: bootloader, drivers, users
  configuration.nix       # Your packages and settings
```

## How it works

**Two-layer approach:**
1. **Base image** (`base.nix`): Minimal bootable system - builds fast on macOS
2. **User config** (`configuration.nix`): Your packages and settings - applied inside VM

**Build process:**
- `just` builds minimal base image with `nixos-generators` (raw-efi format)
- Base image is tiny and fast to build (no packages installed)
- Clone this repo inside the VM on first boot
- Apply your full configuration with `nixos-rebuild`

**Why this approach:**
- Base image builds in seconds (minimal dependencies)
- Config lives in `~/nix` (normal ownership, easy git workflow)
- No need to rebuild image for config changes
- Single repo for both build tools and NixOS config
- Ready to extend with home-manager later

## Customizing the VM

**Add packages and settings:**
1. Edit `nixos/configuration.nix` in your local repo
2. Inside VM: `cd ~/nix/nixos`
3. Pull changes: `git pull`
4. Apply: `sudo nixos-rebuild switch --flake .`
5. Test and verify
6. Commit changes: `git add . && git commit && git push`

**Workflow tips:**
- Edit on macOS, apply in VM (or edit directly in VM with neovim)
- Use `git` inside VM to track changes
- The flake imports both `base.nix` and `configuration.nix`
- Config lives in `~/nix` (user-owned, no sudo needed for git/docker)

**Modify base system:**
Edit `nixos/base.nix` for bootloader, kernel, drivers, users, etc.
Then rebuild image: `just` (on macOS)

## Flake-based configuration

**Why flakes:**
- Reproducible builds with locked dependencies
- Same nixpkgs version everywhere
- No NIX_PATH needed

**How it works:**
- `nixos/flake.nix` defines the system configuration
- Imports both `base.nix` and `configuration.nix`
- `flake.lock` pins exact nixpkgs version
- Git repo required for flake pure evaluation

**Updating nixpkgs:**
```bash
cd ~/nix/nixos
nix flake update
git add flake.lock
git commit -m "chore: update nixpkgs"
sudo nixos-rebuild switch --flake .
```

**Useful alias:**
```bash
alias nrs='cd ~/nix/nixos && sudo nixos-rebuild switch --flake .'
```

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
