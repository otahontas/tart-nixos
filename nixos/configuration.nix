{ pkgs, ... }:

{
  # System packages
  environment.systemPackages = with pkgs; [
    # Essential tools
    neovim
    htop
    curl

    # Add more packages as needed
    # Example: git is in base.nix, nodejs, python3, etc.
  ];

  # Add other configuration here
  # Examples:
  virtualisation.docker.enable = true;
  networking.firewall.allowedTCPPorts = [ 8080 ];
}
