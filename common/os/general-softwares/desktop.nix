{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Wayland
    wayland-utils
    wl-clipboard

    # Utils
    wl-mirror # mirror screen outputs

    # Libs
    glib
  ];

  programs.dconf = {
    enable = true;
  };

  environment.sessionVariables = {
    XDG_DATA_DIRS = [
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
    ];
  };
}
