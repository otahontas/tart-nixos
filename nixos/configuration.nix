{ pkgs, ... }:

{
  # System packages
  environment.systemPackages = with pkgs; [
    # Essential tools
    neovim
    git
    htop
    curl

    # Add more packages as needed
    # Example: nodejs, python3, etc.
  ];

  # Add other configuration here
  # Examples:
  virtualisation.docker.enable = true;
  networking.firewall.allowedTCPPorts = [ 8080 ];
}
