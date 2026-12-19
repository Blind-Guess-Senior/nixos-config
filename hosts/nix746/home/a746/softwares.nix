{ pkgs, ... }:

let
  developPackages = with pkgs; [
    python3

    # LaTeX
    texliveFull

    # Emulator
    # waydroid
    # waydroid-helper

    # JetBrains
    # jetbrains.clion
    # jetbrains.pycharm
    intellij-idea

    # Unity
    unityhub

    # AI Agents
    # cc-switch # use community v4.x
    # claude-code
    codex
  ];

  officePackages = with pkgs; [
    # Office
    thunderbird
    libreoffice
    #aseprite

    ## Chat & Connection
    feishu
    #discord
    qq
    #wechat-uos
    wemeet
  ];

  servicePackages = with pkgs; [
  ];

  dailyPackages = with pkgs; [
    cloudflared

    calibre

    transmission_4-qt

    tuxguitar
  ];

  workingPackages = with pkgs; [
    # Deemos
    stripe-cli
  ];

  gamePackages = with pkgs; [
    #steamcmd
    osu-lazer-bin
  ];

in
{
  home.packages =
    developPackages
    ++ officePackages
    ++ servicePackages
    ++ dailyPackages
    ++ workingPackages
    ++ gamePackages;
}
