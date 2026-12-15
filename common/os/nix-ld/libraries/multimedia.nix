{ pkgs, ... }:

{
  imports = [
    ../default.nix
  ];

  programs.nix-ld.libraries = with pkgs; [
    # Media framework
    ffmpeg

    # Other things from runtime
    # Audio
    flac
    libogg
    libvorbis
    libsamplerate
    speex

    # Video
    libtheora
    libvpx
    x264
    x265
    svt-av1

    # Images
    libjpeg
    libpng
    libtiff
    librsvg
  ];
}
