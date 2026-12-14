{ config, pkgs, ... }:

let
  rimeConfigFile = "/etc/nixos/common/home/fcitx5/configs/default.custom.yaml";
in
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      # Keep normal priority: NixOS also defines addons = [], which overrides mkDefault.
      addons = with pkgs; [
        fcitx5-gtk
        fcitx5-nord

        # Chinese
        (fcitx5-rime.override {
          rimeDataPkgs = [
            rime-data
            rime-ice
          ];
        })

        # Japanese
        fcitx5-mozc
      ];

      waylandFrontend = true;

      settings = {
        globalOptions = {
          Hotkey = {
            AltTriggerKeys = "";
          };
        };

        inputMethod = {
          GroupOrder."0" = "Default";
          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "rime";
          };
          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "rime";
        };
      };
    };
  };

  xdg.dataFile = {
    "fcitx5/rime/default.custom.yaml".source = config.lib.file.mkOutOfStoreSymlink rimeConfigFile;
  };
}
