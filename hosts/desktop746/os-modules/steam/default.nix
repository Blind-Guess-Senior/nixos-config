{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      extraEnv = {
        XDG_CURRENT_DESKTOP = "niri:KDE";
        KDE_SESSION_VERSION = "6";
      };
    };
  };
}

# Use kde's kconfig to pass proxy config to steam.
# niri:KDE will still be treated as niri in most time
# but the KDE will allow steam to find right proxy config
# through KDE way.
