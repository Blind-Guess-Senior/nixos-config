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
        "https://mirror.sjtu.edu.cn/nix-channels/store?priority=20"
        "https://mirrors.ustc.edu.cn/nix-channels/store?priority=30"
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
    "zswap.shrinker_enabled=1"
  ];

  sops.secrets."nix_access_tokens_github" = {
    sopsFile = ../../secrets/github-access-token.yaml;
    group = "wheel";
    mode = "0440";
  };

  systemd.tmpfiles.rules = [
    # /etc/nixos 目录属组设为 wheel，开启 setgid (2) 以便新建文件默认归属 wheel 组
    "z /etc/nixos 2775 root wheel -"
    # 递归追加 wheel 组权限：
    # - g:wheel:rwX   对已有文件加 rw（大写 X 只对目录和原本可执行的文件加 x，不会把普通 .nix 变成可执行）
    # - d:g:wheel:rwX 对目录设置默认 ACL，之后新建的文件自动 rw-、子目录自动 rwx 且继续继承
    "A+ /etc/nixos - - - - g:wheel:rwX,d:g:wheel:rwX"
  ];
}
