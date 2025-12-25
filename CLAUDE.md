# tart-nixos

Goal: build NixOS images that boot in Tart (Apple Virtualization framework).

## Project structure

```
flake.nix              # dev environment
docs/planning-prompt.md # research prompt for image building
```

## How to build images

Not implemented yet. See `docs/planning-prompt.md` for research plan.

## Key constraints

- Tart uses Apple Virtualization - needs arm64 images
- Tart expects specific disk format (likely raw or qcow2 converted)
- Must boot with virtio drivers
