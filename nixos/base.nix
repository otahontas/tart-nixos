{ pkgs, ... }:

{
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  boot.initrd.availableKernelModules = [
    "virtio_pci"
    "virtio_blk"
    "virtio_net"
  ];

  boot.initrd.kernelModules = [ "virtio_gpu" ];

  boot.kernelParams = [
    "console=tty1"
    "console=hvc0"
    "video=1920x1080"  # Set framebuffer resolution for kmscon
  ];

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

  networking.hostName = "otabox";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  users.users.otahontas = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
    ];
    initialPassword = "otahontas";
  };

  security.sudo.wheelNeedsPassword = false;

  environment.systemPackages = with pkgs; [
    git
    neovim
  ];

  system.stateVersion = "24.11";
}
