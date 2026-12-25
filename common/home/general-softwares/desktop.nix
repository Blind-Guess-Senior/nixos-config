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
    # apostrophe # version 3.4 has bug, use flatpak version now

    # KDE
    kdePackages.kcalc

    # Network
    ## Utilitis
    remmina
    moonlight-qt

    # Multimedia
    mpv
    imv # image viewer
    obs-studio
    gimp3
  ];

  # gnome-text-editor always open file in existed window.
  # solution by https://www.mountainofcode.co.uk/gnome-text-editor-new-window
  # and GPT-6.3-Astra Medium
  xdg.dataFile."applications/org.gnome.TextEditor.desktop".source =
    pkgs.runCommand "org.gnome.TextEditor.desktop" { }
      ''
        substitute \
          ${pkgs.gnome-text-editor}/share/applications/org.gnome.TextEditor.desktop \
          $out \
          --replace-fail "DBusActivatable=true" "DBusActivatable=false" \
          --replace-fail "Exec=gnome-text-editor %U" "Exec=gnome-text-editor --new-window %U"
      '';
}
