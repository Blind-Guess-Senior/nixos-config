{ config, inputs, ... }:

{

  nix = {
    settings = {
      nix-path = [ "nixpkgs=${inputs.nixpkgs}" ];

      experimental-features = [
        "nix-command"
        "flakes"
        "configurable-impure-env"
      ];

      # Nix channels mirror.
      substituters = [
        "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=20"
        "https://mirrors.ustc.edu.cn/nix-channels/store?priority=20"
        "https://mirror.sjtu.edu.cn/nix-channels/store?priority=20"
        "https://cache.nixos.org/"
      ];
      extra-substituters = [
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];

      # GOPROXY for root. e.g. sudo nixos-rebuild switch
      impure-env = [ "GOPROXY=https://goproxy.cn,direct" ];
    };

    extraOptions = ''
      !include ${config.sops.secrets."nix_access_tokens_github".path}
    '';
  };

  # GOPROXY for trusted user. e.g. nix shell
  systemd.services.nix-daemon.environment.GOPROXY = "https://goproxy.cn,direct";

  # Allow unfree
  nixpkgs.config = {
    allowUnfree = true;
    allowInsecurePredicate = _: true;
  };

  boot.kernelParams = [
    "zswap.enabled=1"
  ];

  sops.secrets."nix_access_tokens_github" = {
    sopsFile = ../../secrets/github-access-token.yaml;
    group = "wheel";
    mode = "0440";
  };
}
