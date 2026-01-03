{
  description = "Build custom NixOS images for Tart";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixos-generators }:
    let
      # Dev shell on darwin, images on linux
      darwinSystem = "aarch64-darwin";
      linuxSystem = "aarch64-linux";

      darwinPkgs = import nixpkgs {
        system = darwinSystem;
        config.allowUnfree = true;
      };
    in
    {
      # NixOS image for Tart (aarch64-linux)
      packages.${linuxSystem}.nixos-image = nixos-generators.nixosGenerate {
        system = linuxSystem;
        format = "raw-efi";
        modules = [
          ./nixos/base.nix
          ./nixos/bootstrap.nix
        ];
      };

      # Dev shell for macOS
      devShells.${darwinSystem}.default = darwinPkgs.mkShell {
        packages = with darwinPkgs; [
          tart
          packer
          qemu
          cdrtools
        ];

        shellHook = ''
          echo "tart-nixos dev environment"
          echo "  tart:   $(tart --version 2>/dev/null || echo 'available')"
          echo "  packer: $(packer --version)"
          echo "  qemu:   $(qemu-system-aarch64 --version | head -1)"
        '';
      };
    };
}
