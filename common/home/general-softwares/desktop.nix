{ pkgs, ... }:

{
  imports = [
    ../_deps/gtk
    ../_deps/qt
  ];

  home.packages = with pkgs; [
    # Utils
    wl-clipboard
    cliphist

    # Office
    bitwarden-desktop
    ## Document Processing
    pandoc
    obsidian
    kdePackages.okular
    gnome-text-editor
    apostrophe

    # KDE
    kdePackages.kcalc

    # Network
    ## Utilitis
    remmina
    moonlight-qt

    # Multimedia
    mpv
    obs-studio
    gimp3
    flameshot
  ];
}
