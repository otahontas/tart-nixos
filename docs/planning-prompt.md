# Research: building NixOS images for Tart

## Goal

Figure out how to build bootable NixOS images that work with Tart (Apple Virtualization framework on macOS).

## Your tasks

### 1. Understand Tart's requirements

Research Tart's image format:
- Visit https://tart.run/quick-start/ - understand how Tart VMs work
- Check https://github.com/cirruslabs/linux-image-templates - see how they build Linux images
- What disk format does Tart expect? (raw, qcow2, something else?)
- What boot method? (UEFI required for Apple Virtualization)
- What architecture? (arm64 only on Apple Silicon)

### 2. Check nixos-generators

Look at nixos-generators output formats:
- `nix flake show github:nix-community/nixos-generators`
- Which formats might work? (raw, qcow2, iso, etc.)
- Does any format already support Apple Virtualization?

### 3. Study the linux-image-templates repo

The Cirrus Labs repo builds Linux images for Tart:
- How do they build images? (Packer? Direct disk creation?)
- What's their boot configuration?
- Can we adapt their approach for NixOS?

### 4. Research Apple Virtualization requirements

- UEFI boot with arm64
- Virtio drivers needed?
- Any special kernel parameters?

## Output

Create a plan document at `docs/build-plan.md` with:
- Chosen approach (nixos-generators format, packer, custom script, etc.)
- Step-by-step build process
- NixOS configuration requirements (bootloader, drivers, etc.)
- Any blockers or unknowns

## Constraints

- Must produce arm64 images (aarch64-linux)
- Must boot via UEFI
- Should be reproducible via nix
- Keep it simple - minimal working image first
