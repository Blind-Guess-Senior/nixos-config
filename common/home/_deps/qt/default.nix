{ pkgs, ... }:

{
  qt = {
    enable = true;
    platformTheme = {
      name = "qtct";
    };
    style = {
      name = "breeze";
    };
  };

  home.packages = with pkgs; [
    kdePackages.breeze
    kdePackages.breeze-icons
  ];
}
