{ pkgs, ... }:

{
  home.packages = with pkgs; [
    tmux
    yazi
    rar
    sops
    jq # JSON processer
    just # Command runner
    trash-cli # Safely remove files
  ];
}
