{ pkgs, ... }:

{
  # Add your packages here
  environment.systemPackages = with pkgs; [
    # Development tools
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
