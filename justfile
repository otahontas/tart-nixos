# Rebuild and recreate the VM
default:
    #!/usr/bin/env bash
    set -euo pipefail

    # Build image
    nix build .#nixos-image --system aarch64-linux

    # Clean up old VM
    tart delete nixos 2>/dev/null || true

    # Create new VM and set disk
    tart create --linux nixos
    tart set nixos --disk $(readlink result)/nixos.img

    echo "✓ VM ready. Run with: tart run nixos"
