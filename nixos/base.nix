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

  systemd.tmpfiles.rules = [
    "d /etc/nixos 0755 otahontas wheel - -"
  ];

  environment.systemPackages = with pkgs; [
    git
    neovim
  ];

  system.stateVersion = "24.11";
}
