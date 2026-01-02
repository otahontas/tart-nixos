# NixOS configuration for Tart (Apple Virtualization)
{ pkgs, ... }:

{
  # Bootloader - GRUB with EFI (required by Apple Virtualization)
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  # Virtio modules for Apple Virtualization framework
  boot.initrd.availableKernelModules = [
    "virtio_pci"
    "virtio_blk"
    "virtio_net"
  ];

  # Load virtio-gpu early for framebuffer console
  boot.initrd.kernelModules = [ "virtio_gpu" ];

  # Console configuration for Apple Virtualization
  # tty1 = framebuffer console (what you see in the Tart window)
  # hvc0 = hypervisor console (serial, for --serial flag)
  boot.kernelParams = [
    "console=tty1"
    "console=hvc0"
  ];

  # Disk configuration
  boot.growPartition = true;
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
    autoResize = true;
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/ESP";
    fsType = "vfat";
  };

  # Networking
  networking.hostName = "nixos-tart";

  # Enable flakes for in-VM nixos-rebuild
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Admin user with password login
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "admin";
  };

  # Allow wheel group to sudo without password (convenient for VMs)
  security.sudo.wheelNeedsPassword = false;

  # Set up /etc/nixos/ for flake-based in-VM rebuilds
  # Copy all necessary files so they can be edited in-VM
  environment.etc."nixos/flake.nix".text = builtins.readFile ./flake.nix;
  environment.etc."nixos/flake.lock".text = builtins.readFile ./flake.lock;
  environment.etc."nixos/base.nix".text = builtins.readFile ./base.nix;
  environment.etc."nixos/configuration.nix".text = builtins.readFile ./configuration.nix;

  # Minimal packages needed to initialize /etc/nixos as git repo
  environment.systemPackages = with pkgs; [
    git  # Required for flake to work (flakes need git repo)
  ];

  system.stateVersion = "24.11";
}
