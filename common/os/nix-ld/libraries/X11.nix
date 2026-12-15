{ pkgs, ... }:

{
  imports = [
    ./desktop.nix
  ];

  programs.nix-ld.libraries = with pkgs; [
    # Without these it silently fails
    # X11 extensions
    libxinerama
    libxcursor
    libxrender
    libxscrnsaver
    libxi

    # Session management
    libSM
    libICE

    # Toolkit and fonts
    libxt
    libxmu
    libxft
  ];
}
