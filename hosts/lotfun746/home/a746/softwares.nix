{ pkgs, ... }:

let
  developPackages = with pkgs; [
    python3

    # AI Agents
    cc-switch-cli
    # claude-code
    codex
  ];

  servicePackages = with pkgs; [
  ];

  dailyPackages = with pkgs; [
    cloudflared
  ];
in
{
  home.packages = developPackages ++ servicePackages ++ dailyPackages;
}
