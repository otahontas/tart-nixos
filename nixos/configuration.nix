{ pkgs, ... }:

{
  # Console-only setup with kmscon
  services.kmscon = {
    enable = true;
    hwRender = false; # No GPU acceleration in Tart VM

    fonts = [
      {
        name = "JetBrainsMono Nerd Font";
        size = 14;
      }
    ];

    extraConfig = ''
      # Font settings
      font-size=14
      font-dpi=96

      # Catppuccin Latte color palette
      palette=custom

      # Base colors (16 ANSI colors)
      palette-black=92,95,119           # Surface 1
      palette-red=210,15,57             # Red
      palette-green=64,160,43           # Green
      palette-yellow=223,142,29         # Yellow
      palette-blue=30,102,245           # Blue
      palette-magenta=136,57,239        # Mauve
      palette-cyan=4,165,229            # Sapphire
      palette-light-grey=156,160,176    # Subtext 0

      palette-dark-grey=108,111,133     # Surface 2
      palette-light-red=230,69,83       # Maroon
      palette-light-green=64,160,43     # Green (bright)
      palette-light-yellow=254,100,11   # Peach
      palette-light-blue=32,159,181     # Sky
      palette-light-magenta=234,118,203 # Pink
      palette-light-cyan=23,146,153     # Teal
      palette-white=76,79,105           # Text

      # Foreground/Background
      palette-foreground=76,79,105      # Text
      palette-background=239,241,245    # Base
    '';
  };

  # Install JetBrainsMono Nerd Font
  fonts.packages = with pkgs; [
    (nerdfonts.override { fonts = [ "JetBrainsMono" ]; })
  ];

  environment.systemPackages = with pkgs; [
    neovim
    htop
    curl
    git
  ];

  virtualisation.docker.enable = true;
}
