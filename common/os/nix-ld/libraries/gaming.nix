{ pkgs, ... }:

{
  imports = [
    ./desktop.nix
    ./graphics.nix
    ./multimedia.nix
  ];

  programs.nix-ld.libraries = with pkgs; [
    # Verified games requirements
    # Import X11.nix for libxt and libxmu. multimedia.nix supplies libogg and libvorbis.
    # SDL 1.x
    SDL
    SDL_image
    SDL_ttf
    SDL_mixer

    # SDL 2.x
    SDL2
    SDL2_image
    SDL2_ttf
    SDL2_mixer

    # OpenGL utilities
    freeglut
    glew_1_10

    # Legacy compatibility
    libpng12
    libidn

    # Game runtime
    tbb
    libmikmod
    libcaca
  ];
}
