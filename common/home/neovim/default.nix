{ config, ... }:

let
  nvimPath = "/etc/nixos/common/home/neovim/configs";
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    sideloadInitLua = true;
  };

  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink nvimPath;
}
