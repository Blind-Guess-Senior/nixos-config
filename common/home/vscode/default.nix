{ config, pkgs, ... }:

let
  vscodePath = "/etc/nixos/common/home/vscode/configs";
in
{
  programs.vscode = {
    enable = true;

    profiles.default.extensions = with pkgs.nix-vscode-extensions.vscode-marketplace-release; [
      # About Format
      xaver.clang-format

      # About Remote
      ms-vscode-remote.remote-containers
      ms-vscode-remote.remote-ssh
      ms-vscode.remote-explorer

      # About Utilities
      mkhl.direnv

      # About Language
      ## Programming Language
      jnoortheen.nix-ide
      sumneko.lua
      johnnymorganz.stylua
      ## Mark & Document Language
      yzhang.markdown-all-in-one
      james-yu.latex-workshop
      tamasfe.even-better-toml
      redhat.vscode-yaml
      kdl-org.kdl
      redhat.vscode-xml

      # About Others
    ];
  };

  xdg.configFile = {
    "Code/User/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${vscodePath}/settings.json";
    "Code/User/keybindings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${vscodePath}/keybindings.json";
  };
}
