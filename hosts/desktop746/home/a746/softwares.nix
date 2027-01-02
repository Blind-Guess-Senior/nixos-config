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
    (qq.overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ nettle_3 ];
    })) # temporary fix of 20261226 nettle update issue
    wemeet

    xournalpp
  ];

  servicePackages = with pkgs; [
    antimicrox
  ];

  dailyPackages = with pkgs; [
    # calibre
    # transmission_4-qt
    tuxguitar

    kdePackages.kleopatra

    appimage-run # run appimage apps

    telegram-desktop
  ];

  gamePackages = with pkgs; [
    # osu-lazer-bin
  ];
in
{
  home.packages =
    developPackages ++ officePackages ++ servicePackages ++ dailyPackages ++ gamePackages;
}
