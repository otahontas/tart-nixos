{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    neovim
    htop
    curl
  ];

  virtualisation.docker.enable = true;
}
