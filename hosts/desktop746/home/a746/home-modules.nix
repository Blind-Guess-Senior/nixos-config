{ ... }:

{
  imports = [
    ../../../../common/home/desktop-envrionment/niri.nix

    ./softwares.nix

    ../../../../common/home/general-softwares/utils.nix
    ../../../../common/home/general-softwares/develop.nix
    ../../../../common/home/general-softwares/desktop.nix
    ../../../../common/home/general-softwares/fun.nix

    ../../../../common/home/antigravity
    ../../../../common/home/cc-switch
    ../../../../common/home/chromium
    ../../../../common/home/direnv
    ../../../../common/home/fcitx5
    ../../../../common/home/firefox
    ../../../../common/home/fonts
    ../../../../common/home/gpu-screen-recorder
    ../../../../common/home/neovim
    ../../../../common/home/vscode
    ../../../../common/home/zoxide

    ./fish
    ./git
    ./godot
    ./gpu-screen-recorder
    ./lutris
    ./niri
    ./obs
    ./sops-nix
    ./tablet
    ./voice-input

    ./dev-envs
  ];
}
