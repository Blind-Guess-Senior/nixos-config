{ config, ... }:

let
  configurationDir = "/etc/nixos/hosts/desktop746/home/a746/tablet/configs/Configurations";
  presetsDir = "/etc/nixos/hosts/desktop746/home/a746/tablet/configs/Presets";

  presets = [
    "1060 Pro (16K) Default.json"
    "1060 Pro (16K) 16:9.json"
    "1060 Pro (16K) 16:9 Dual-Screen.json"
  ];
in
{
  xdg.configFile = {
    "OpenTabletDriver/Configurations/Gaomon/1060 Pro (16K).json".source =
      config.lib.file.mkOutOfStoreSymlink "${configurationDir}/Gaomon/1060 Pro (16K).json";
  }
  // builtins.listToAttrs (
    map (name: {
      name = "OpenTabletDriver/Presets/${name}";
      value.source = config.lib.file.mkOutOfStoreSymlink "${presetsDir}/${name}";
    }) presets
  );
}
