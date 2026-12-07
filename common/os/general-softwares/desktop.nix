{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Wayland
    wayland-utils
    wl-clipboard

    # Utils
    wl-mirror # mirror screen outputs
  ];

  programs.dconf = {
    enable = true;
  };
}
