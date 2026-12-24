{ portal }:

{ config, lib, ... }:

let
  cfg = config.custom.niri;
in
{
  options.custom.niri = {
    configPath = lib.mkOption {
      type = lib.types.str;
      default = "/etc/nixos/common/home/wayland-compositor/niri/configs";
      description = "Path to the Niri configuration directory symlinked to ~/.config/niri.";
    };
  };

  imports = [
    (portal { desktop = "niri"; })
  ];

  config = {
    wayland.windowManager.niri = {
      enable = true;
      portalPackage = null;
    };

    xdg.configFile."niri".source = config.lib.file.mkOutOfStoreSymlink cfg.configPath;
  };
}
