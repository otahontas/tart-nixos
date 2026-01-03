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
# Inside VM, first time only: initialize git repo
cd /etc/nixos
sudo git init
sudo git config --global user.email "admin@nixos-tart"
sudo git config --global user.name "Admin"
sudo git add .
sudo git commit -m "Initial configuration"

# Apply configuration
sudo nixos-rebuild switch --flake .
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
| GUI console | `just start` or `tart run otabox` |
| Serial console | `tart run otabox --serial` |

## Project structure

```
flake.nix                 # nixos-generators build + dev shell
nixos/flake.nix           # Flake for in-VM rebuilds
nixos/flake.lock          # Locked nixpkgs version
nixos/base.nix            # Minimal base: bootloader, drivers, users
nixos/configuration.nix   # Your packages and settings
justfile                  # Build and VM management commands
```

## How it works

**Two-layer configuration:**
1. **Base image** (`base.nix`): Minimal bootable system - builds fast
2. **User config** (`configuration.nix`): Your packages and settings - applied inside VM

**Build process:**
- `just` builds minimal image with `nixos-generators` (raw-efi format)
- All flake files and configs are baked into `/etc/nixos/` in the image
- Login via Tart console and run `sudo nixos-rebuild switch --flake /etc/nixos` to install user packages

**Why this approach:**
- Base image builds fast (no package installation)
- User config changes don't require image rebuild
- Experiment inside VM, commit configuration.nix when happy
- Console-based workflow (no SSH overhead)

## Customizing the VM

**Add packages and settings:**
1. Edit `nixos/configuration.nix` (git-tracked)
2. Rebuild base image: `just` (fast, doesn't install packages yet)
3. Start VM: `just start`
4. Login via Tart console (admin/admin)
5. **First time only:** Initialize /etc/nixos as a git repo:
   ```bash
   cd /etc/nixos
   sudo git init
   sudo git config --global user.email "admin@nixos-tart"
   sudo git config --global user.name "Admin"
   sudo git add .
   sudo git commit -m "Initial configuration"
   ```
6. Apply configuration: `sudo nixos-rebuild switch --flake .`

**Note:** The flake in `/etc/nixos/` imports both base.nix and configuration.nix. We use git because flakes require pure evaluation.

**Modify base system:**
Edit `nixos/base.nix` for:
- Bootloader and kernel settings
- Filesystem configuration
- Virtio drivers for Apple Virtualization
- User accounts and sudo rules
- Anything needed before first boot

Then rebuild: `just`

## Flake-based configuration

**Why flakes:**
- **Reproducible builds**: `flake.lock` pins exact nixpkgs version
- **No NIX_PATH needed**: Self-contained configuration
- **Same nixpkgs everywhere**: Build-time and runtime use identical versions
- **Modern Nix**: Follows best practices for NixOS configuration

**How it works:**
- `/etc/nixos/flake.nix` defines the system configuration
- It imports both `base.nix` (base system) and `configuration.nix` (your packages/settings)
- `flake.lock` ensures reproducible builds with pinned dependencies
- `/etc/nixos` is initialized as a git repo so flakes can access it in pure mode
- `nixos-rebuild switch --flake .` (from /etc/nixos) rebuilds using the flake

**Updating nixpkgs:**
Inside the VM:
```bash
cd /etc/nixos
sudo nix flake update
sudo git add flake.lock
sudo git commit -m "Update nixpkgs"
sudo nixos-rebuild switch --flake .
```

**Tip:** Add this alias to your shell inside the VM for convenience:
```bash
alias nrs='cd /etc/nixos && sudo nixos-rebuild switch --flake .'
```
Then you can just run `nrs` to rebuild!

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

## Requirements

- macOS with Apple Silicon
- Nix with flakes enabled
- nix-darwin with `nix.linux-builder.enable = true` (for building aarch64-linux images)
