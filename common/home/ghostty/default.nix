{ config, pkgs, ... }:

let
  ghosttyPath = "/etc/nixos/common/home/ghostty/configs";
in
{
  programs.ghostty = {
    enable = true;
  };
  home.packages = [ pkgs.ghostty.terminfo ];

  xdg.configFile."ghostty".source = config.lib.file.mkOutOfStoreSymlink ghosttyPath;
}
