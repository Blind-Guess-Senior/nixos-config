{pkgs,...}:

{
  environment.systemPackages = with pkgs; [
    vim
    neovim

    wget
    git
    
    ethtool
    dig
    
    nixd
  ];
}