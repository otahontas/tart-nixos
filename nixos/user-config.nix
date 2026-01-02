{ pkgs, ... }:

{
  # Add your packages here
  environment.systemPackages = with pkgs; [
    # Development tools
    git
    htop
    curl
    docker

    # Add more packages as needed
    # Example: docker, nodejs, python3, etc.
  ];

  # Add other configuration here
  # Examples:
  services.docker.enable = true;
  virtualisation.docker.enable = true;
  networking.firewall.allowedTCPPorts = [ 8080 ];
}
