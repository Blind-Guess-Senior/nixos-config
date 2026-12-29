{ pkgs, ... }:

{
  xdg.desktopEntries."godot-dev" = {
    name = "Godot (DevEnv)";
    genericName = "Libre game engine";
    exec = "godot-dev -c godot %f";
    icon = "${pkgs.godot}/share/icons/hicolor/scalable/apps/godot.svg";
    terminal = false;
    categories = [
      "Development"
      "IDE"
    ];
    mimeType = [ "application/x-godot-project" ];
  };

  home.file.".local/share/godot/export_templates".source =
    "${pkgs.godot_4_7-export-templates-bin}/share/godot/export_templates";
}
