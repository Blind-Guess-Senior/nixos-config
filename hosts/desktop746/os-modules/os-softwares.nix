{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    compsize # file size with compression info
    efibootmgr # boot manager
  ];
}
