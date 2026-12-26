{ pkgs, ... }:

let
  developPackages = with pkgs; [
    python3

    # AI Agents
    codex

    texliveFull
    # intellij-idea
    # unityhub
  ];

  officePackages = with pkgs; [
    thunderbird
    libreoffice
    feishu
    qq
    wemeet
  ];

  dailyPackages = with pkgs; [
    # calibre
    # transmission_4-qt
    tuxguitar

    kdePackages.kleopatra

    appimage-run # run appimage apps
  ];

  gamePackages = with pkgs; [
    # osu-lazer-bin
  ];
in
{
  home.packages = developPackages ++ officePackages ++ dailyPackages ++ gamePackages;
}
