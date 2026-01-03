{ pkgs, ... }:

{
  # Set up /etc/nixos/ for flake-based in-VM rebuilds.
  # These files are seeded here for the initial image generation.
  # We use a post-activation script to convert the symlinks (created by environment.etc)
  # into real writable files so the user can edit them immediately.
  
  environment.etc."nixos/flake.nix".source = ./flake.nix;
  environment.etc."nixos/flake.lock".source = ./flake.lock;
  environment.etc."nixos/base.nix".source = ./base.nix;
  environment.etc."nixos/configuration.nix".source = ./configuration.nix;
  environment.etc."nixos/init.sh".source = ./init.sh;

  system.activationScripts.makeNixosFilesWritable = {
    text = ''
      echo "Making /etc/nixos files writable..."
      cd /etc/nixos
      for f in flake.nix flake.lock base.nix configuration.nix init.sh; do
        if [ -L "$f" ]; then
          real_path=$(${pkgs.coreutils}/bin/readlink -f "$f")
          ${pkgs.coreutils}/bin/cp --remove-destination "$real_path" "$f"
          ${pkgs.coreutils}/bin/chmod 644 "$f"
        fi
      done
      # Make init.sh executable
      ${pkgs.coreutils}/bin/chmod 755 init.sh
    '';
    deps = [];
  };
}
