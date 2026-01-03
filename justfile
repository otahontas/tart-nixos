vm_name := "otabox"

# Build base image (doesn't start VM)
default: rebuild

# Build minimal base image and configure VM
rebuild:
    #!/usr/bin/env bash
    set -euo pipefail
    tart delete {{vm_name}} 2>/dev/null || true
    nix build .#nixos-image --system aarch64-linux
    tart create --linux {{vm_name}}
    tart set {{vm_name}} --cpu 6 --memory 24576 --disk-size 50 --display 1920x1080 --disk $(readlink result)/nixos.img

# Start the VM
start:
    tart run {{vm_name}}

# Stop the VM
stop:
    tart stop {{vm_name}}
