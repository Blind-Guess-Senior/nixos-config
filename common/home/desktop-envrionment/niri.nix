{ pkgs, utils, ... }:

{
  imports = [
    (utils.importWayland {
      compositor = "niri";
      portal = "niri-mix";
    })

    ../../../common/home/ghostty
    ../../../common/home/mako
    ../../../common/home/waybar
  ];

  services.network-manager-applet.enable = true;
  services.hyprpolkitagent.enable = true;
  services.xembed-sni-proxy.enable = true; # xembed compatibility for display X11 system tray to sni which used in wayland.

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "${pkgs.alacritty}/bin/alacritty --class '{cmd}' -T '{cmd}' -e {cmd}";
      };
    };
  };

  home.packages = with pkgs; [
    pwvucontrol # Sound control
    playerctl # Media play control
    brightnessctl
    kdePackages.systemsettings
    networkmanagerapplet # Used for remember wifi passwd
    ringboard-wayland # clipboard

    (kdePackages.dolphin.overrideAttrs (old: {
      qtWrapperArgs = (old.qtWrapperArgs or [ ]) ++ [
        "--set"
        "QT_QPA_PLATFORMTHEME"
        "kde"
        "--prefix"
        "QT_PLUGIN_PATH"
        ":"
        "${kdePackages.plasma-integration}/${qt6.qtbase.qtPluginPrefix}"
      ];
    })) # Dolphin losses icons
    kdePackages.ffmpegthumbs # For Dolphin display video thumbnails
    kdePackages.filelight # disk usage
    kdePackages.konsole # for dolphin
    alacritty # Shell
    alacritty.terminfo

    kdePackages.ark # Compress gui
  ];

  # fix pointer theme
  home.pointerCursor = {
    enable = true;
    name = "breeze_cursors";
    package = pkgs.kdePackages.breeze;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };
}
