vm_name := "otabox"

default: rebuild start

rebuild:
    #!/usr/bin/env bash
    set -euo pipefail
    tart delete {{vm_name}} 2>/dev/null || true
    nix build .#nixos-image --system aarch64-linux
    tart create --linux {{vm_name}}
    tart set {{vm_name}} --cpu 5 --memory 16384 --disk-size 50 --disk $(readlink result)/nixos.img

start:
    tart run {{vm_name}}

stop:
    tart stop {{vm_name}}
