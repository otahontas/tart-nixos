{
  description = "Build custom NixOS image for Tart";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixos-generators,
    }:
    let
      darwinSystem = "aarch64-darwin";
      linuxSystem = "aarch64-linux";

      darwinPkgs = import nixpkgs {
        system = darwinSystem;
        config.allowUnfree = true;
      };
    in
    {
      packages.${linuxSystem}.nixos-image = nixos-generators.nixosGenerate {
        system = linuxSystem;
        format = "raw-efi";
        modules = [
          ./nixos/base.nix
          ./nixos/bootstrap.nix
        ];
      };

      devShells.${darwinSystem}.default = darwinPkgs.mkShell {
        packages = with darwinPkgs; [
          tart
          packer
          qemu
          cdrtools
        ];
      };
    };
}
