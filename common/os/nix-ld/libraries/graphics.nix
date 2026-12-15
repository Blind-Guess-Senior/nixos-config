{ pkgs, ... }:

{
  imports = [
    ../default.nix
  ];

  programs.nix-ld.libraries = with pkgs; [
    # Graphics and rendering
    vulkan-loader
    libgbm
    libdrm
    pixman

    # Video acceleration
    libvdpau
  ];
}
