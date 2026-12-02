{ config, ... }:

let
  nvimPath = "/etc/nixos/common/home/nvim/configs";
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    sideloadInitLua = true;
  };

  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink nvimPath;
}
