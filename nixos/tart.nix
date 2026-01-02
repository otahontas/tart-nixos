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

  # Admin user with password login
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "admin";
  };

  # Allow wheel group to sudo without password (convenient for VMs)
  security.sudo.wheelNeedsPassword = false;

  # SSH for remote access
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };

  # Set up /etc/nixos/ for in-VM rebuilds
  environment.etc."nixos/configuration.nix".text = ''
    # Main NixOS configuration - imports both base and user config
    { config, lib, pkgs, modulesPath, ... }:

    {
      imports = [
        ./tart.nix          # Base configuration (bootloader, drivers, SSH)
        ./user-config.nix   # Your packages and settings
      ];
    }
  '';

  environment.etc."nixos/tart.nix".source = ./tart.nix;
  environment.etc."nixos/user-config.nix".source = ./user-config.nix;

  # Minimal base packages (only what's needed to boot and manage the system)
  environment.systemPackages = with pkgs; [
    neovim # Essential for editing configs
  ];

  system.stateVersion = "24.11";
}
