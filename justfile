# Recreate everything from scratch (don't start)

default: rebuild start

rebuild:
    #!/usr/bin/env bash
    set -euo pipefail
    # Remove previous instance
    tart delete nixos 2>/dev/null || true
    # Build new image
    nix build .#nixos-image --system aarch64-linux
    # Create new instance with explicit resource limits
    tart create --linux nixos
    # 50% cpu, 50% memory, 50GB disk
    tart set nixos --cpu 5 --memory 16384 --disk-size 50 --disk $(readlink result)/nixos.img
    echo "✓ Everything rebuilt. Start with: 'just start'"

# Start the current instance
start:
    tart run nixos

# Stop the current instance
stop:
    tart stop nixos

clean:
    nix-collect-garbage -d
