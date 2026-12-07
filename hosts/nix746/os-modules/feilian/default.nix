{
  config,
  pkgs,
  lib,
  ...
}:

let
  version = "3.3.22";
  appDir = "/opt/apps/com.volcengine.feilian/files";
  stateDir = "/var/lib/feilian";

  payload = pkgs.stdenvNoCC.mkDerivation {
    pname = "feilian-payload";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://cdn.isealsuite.com/linux/FeiLian_Linux_amd64_v3.3.22_r9574_c77b83.deb";
      hash = "sha256-qBvSop0H15XDLv1Wgk1eDuEckwCLtA1vJg5yN1+JRsk=";
    };

    nativeBuildInputs = [ pkgs.dpkg ];
    dontBuild = true;
    dontFixup = true;

    unpackPhase = ''
      runHook preUnpack
      dpkg-deb -x "$src" .
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/libexec" "$out/share/applications" "$out/share/icons"
      cp -a ".${appDir}" "$out/libexec/feilian"
      cp -a usr/share/icons/hicolor "$out/share/icons/"
      install -m 644 usr/share/applications/corplink.desktop "$out/share/applications/feilian.desktop"
      substituteInPlace "$out/share/applications/feilian.desktop" \
        --replace-fail 'Exec=env NODE_ENV=production ${appDir}/corplink --no-sandbox %U' 'Exec=feilian %U'
      install -Dm644 etc/NetworkManager/dnsmasq.d/corplink.conf "$out/share/feilian/dnsmasq.conf"
      runHook postInstall
    '';

    meta.license = lib.licenses.unfree;
  };

  # The daemon already runs as root. Its hardware probes do not need host PAM.
  daemonSudo = pkgs.writeShellScriptBin "sudo" ''
    if [[ "''${1:-}" == -n || "''${1:-}" == --non-interactive ]]; then
      shift
    fi
    if [[ "''${1:-}" == -- ]]; then
      shift
    fi
    exec "$@"
  '';

  mkRuntime =
    {
      pname,
      runScript,
      daemon ? false,
    }:
    pkgs.buildFHSEnv {
      inherit pname version runScript;

      extraBuildCommands = ''
        mkdir -p "$out${appDir}"
      '';

      targetPkgs =
        p:
        with p;
        [
          alsa-lib
          at-spi2-atk
          at-spi2-core
          atk
          audit
          bash
          cairo
          coreutils
          cups
          dbus
          dnsmasq
          expat
          gdk-pixbuf
          glib
          gtk3
          iproute2
          iptables
          iw
          libcanberra-gtk3
          libdrm
          libgbm
          libGL
          libhandy
          libselinux
          libX11
          libXcomposite
          libXcursor
          libXdamage
          libXext
          libXfixes
          libXi
          libXrandr
          libXrender
          libXtst
          libxcb
          libxcrypt-legacy
          libxkbcommon
          networkmanager
          nspr
          nss
          nss.tools
          pango
          procps
          stdenv.cc.cc.lib
          systemd
          udisks2
          util-linux
          zlib
        ]
        ++ lib.optionals daemon [
          dmidecode
          gawk
          gnugrep
          pciutils
          daemonSudo
        ];

      extraBwrapArgs = [
        "--bind ${stateDir} ${appDir}"
        "--bind /etc/NetworkManager /etc/NetworkManager"
      ]
      ++ lib.optionals daemon [ "--cap-add ALL" ];
    };

  gui = mkRuntime {
    pname = "feilian";
    runScript = pkgs.writeShellScript "feilian-gui" ''
      cd ${appDir}
      export NODE_ENV=production
      if [[ "''${1:-}" == --user-helper ]]; then
        exec ./bin/corplink-uc --cmd=normal --switch-process-privilege=user --switch-smaster-process
      fi
      exec ./corplink --no-sandbox "$@"
    '';
  };

  daemon = mkRuntime {
    pname = "feilian-service";
    daemon = true;
    runScript = pkgs.writeShellScript "feilian-daemon" ''
      export PATH="/usr/bin:/usr/sbin:$PATH"
      cd ${appDir}
      exec ./corplink-service
    '';
  };
in
{
  assertions = [
    {
      assertion = config.networking.networkmanager.enable;
      message = "FeiLian requires NetworkManager.";
    }
  ];

  environment.systemPackages = [
    gui
    payload
  ];
  boot.kernelModules = [ "tun" ];

  environment.etc = {
    "NetworkManager/dnsmasq.d/corplink.conf".source = "${payload}/share/feilian/dnsmasq.conf";
    "xdg/autostart/corplink-uc-ui.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=FeiLian user helper
      Exec=${gui}/bin/feilian --user-helper
    '';
  };

  systemd.tmpfiles.rules = [
    "d /etc/NetworkManager/conf.d 0755 root root -"
  ];

  systemd.services.corplink = {
    description = "FeiLian service";
    wantedBy = [ "multi-user.target" ];
    wants = [ "NetworkManager.service" ];
    after = [ "NetworkManager.service" ];
    path = [
      pkgs.coreutils
      pkgs.rsync
    ];

    preStart = ''
      source=${payload}/libexec/feilian
      if [[ "$(cat .nix-package 2>/dev/null || true)" != "$source" ]]; then
        rsync -rlt --chmod=u+w "$source/" ./
        mkdir -p data/edlp/back_paks/{ui,cfg}
        printf '%s\n' "$source" > .nix-package
      fi
    '';

    serviceConfig = {
      StateDirectory = "feilian";
      StateDirectoryMode = "0755";
      WorkingDirectory = stateDir;
      ExecStart = "${daemon}/bin/feilian-service";
      ExecStopPost = "${pkgs.coreutils}/bin/rm -f /etc/NetworkManager/conf.d/corplink-nm.conf";
      Restart = "always";
      RestartSec = "3s";
    };
  };
}
