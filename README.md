# nixos-tart

custom nixos image to be ran through tart: <https://tart.run> using apples virtualization framework

## requirements

- macOS with Apple Silicon
- Nix with flakes enabled
- nix-darwin with `nix.linux-builder.enable = true` (for building aarch64-linux images)

## dev env

nixos direnv is used for setting up the build env (tart, packer). Note that you need to set the linux-builder for the full system.

enter develop using `direnv allow` (or `nix develop`)

then doing `just` (re)builds the nixos image and starts the container, see justfile for all of the recipes

## Setup

- two layer-config:
    1. base image, `base.nix`: minimal bootable system
    2. user config, `configuration.nix`: actual packages and settings, applied inside vm
