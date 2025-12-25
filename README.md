# tart-nixos

I want to run NixOS in Tart VMs on my Mac. This project will build custom NixOS images compatible with Apple Virtualization framework.

## Status

**Not working yet** - still figuring out how to build bootable images.

## Usage

```bash
# enter dev environment
nix develop

# or with direnv
direnv allow
```

## What's here

- `flake.nix` - dev environment with tart, packer, qemu
- `docs/planning-prompt.md` - prompt for Claude to research image building
