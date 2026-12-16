{ ... }:

{
  imports = [
    ./softwares.nix
    ../../../../common/home/general-softwares/utils.nix

    ../../../../common/home/direnv
    ../../../../common/home/fish
    ../../../../common/home/git
    ../../../../common/home/neovim
  ];
}
