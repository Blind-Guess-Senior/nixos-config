{ pkgs, ... }:

let
  mkVSCode = import ../helpers/_vscode.nix { inherit pkgs; };

  rust-vscode = mkVSCode {
    name = "rust";
    extensions = with pkgs.nix-vscode-extensions.vscode-marketplace-release; [
      # About Remote
      ms-vscode-remote.remote-containers
      ms-vscode-remote.remote-ssh
      ms-vscode.remote-explorer

      # About Utilities
      eamodio.gitlens
      mkhl.direnv

      # About Language
      rust-lang.rust-analyzer
      jnoortheen.nix-ide
      ## Mark & Document Language
      tamasfe.even-better-toml
      yzhang.markdown-all-in-one
      redhat.vscode-yaml
    ];
  };
in
pkgs.mkShell {
  packages =
    (with pkgs; [
      rustc
      cargo
      cargo-edit
      rustfmt
      bacon
      clippy
      rust-analyzer

      clang

      pkg-config
      treefmt
      openssl
      git
    ])
    ++ rust-vscode;

  env = {
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
    LIBCLANG_PATH = "${pkgs.libclang.lib}/lib";
  };
}
