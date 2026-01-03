{
  description = "NixOS configuration for Tart VM";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  };

  outputs =
    { self, nixpkgs }:
    {
      nixosConfigurations.otabox = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [
          ./base.nix
          ./configuration.nix
        ];
      };
    };
}
