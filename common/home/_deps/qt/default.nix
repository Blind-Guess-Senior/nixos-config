{ pkgs, ... }:

{
  qt = {
    enable = true;
    platformTheme = {
      name = "qtct";
    };
  };

  xdg.configFile."qt6ct/qt6ct.conf".text = ''
    [Appearance]
    icon_theme=breeze
    style=Breeze
    [Fonts]
    fixed="Hack,10"
    general="Noto Sans,10"
  '';

  home.packages = with pkgs; [
    kdePackages.breeze
    kdePackages.breeze-icons
  ];
}
