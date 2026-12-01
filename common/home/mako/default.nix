{ config, ... }:

let
  makoPath = "/etc/nixos/common/home/mako/config";
in
{
  services.mako.enable = true;

  xdg.configFile."mako/config".source = config.lib.file.mkOutOfStoreSymlink makoPath;
}
