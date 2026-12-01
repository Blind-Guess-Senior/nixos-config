{ pkgs }:

let
  mkVSCode = import ../../helpers/_vscode.nix { inherit pkgs; };

  go-vscode-tools = mkVSCode {
    name = "go-pure";
    extensions = with pkgs.nix-vscode-extensions.vscode-marketplace-release; [
      # About Remote
      ms-vscode-remote.remote-containers
      ms-vscode-remote.remote-ssh
      ms-vscode.remote-explorer

      # About Utilities
      eamodio.gitlens
      mkhl.direnv

      # About Language
      golang.go
      jnoortheen.nix-ide
      ## Mark & Document Language
      tamasfe.even-better-toml
      yzhang.markdown-all-in-one
      redhat.vscode-yaml
    ];
  };
in
pkgs.mkShellNoCC {
  hardeningDisable = [ "fortify" ];

  packages =
    (with pkgs; [
      go
      gotools
      gopls
      golangci-lint

      pkg-config
      treefmt
      openssl
      git
    ])
    ++ go-vscode-tools;

  env = {
    GOROOT = "${pkgs.go}/share/go";
    GOTOOLCHAIN = "local"; # always use local toolchain rather than download from web.
  };
}
