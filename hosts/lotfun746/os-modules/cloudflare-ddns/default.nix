{ config, pkgs, ... }:

let
  wanIp = pkgs.writeShellScript "wan-ip" ''
    set -o pipefail

    ip="$(
      ${pkgs.miniupnpc}/bin/upnpc -u http://192.168.5.1:52869/gatedesc.xml -s \
        | ${pkgs.gawk}/bin/awk '/^ExternalIPAddress = / {print $3}'
    )" || exit 1

    if [ -z "$ip" ] || [ "$ip" = "0.0.0.0" ]; then
      exit 1
    fi

    printf '%s\n' "$ip"
  '';

  webhook = config.services.webhook;
in
{
  services.webhook = {
    enable = true;
    ip = "127.0.0.1";

    hooks.wan-ip = {
      execute-command = "${wanIp}";
      http-methods = [ "GET" ];
      include-command-output-in-response = true;
    };
  };

  services.cloudflare-ddns = {
    enable = true;
    credentialsFile = config.sops.secrets."cloudflare-ddns".path;

    domains = [
      "lotfun.blind-guess-senior.cc"
    ];

    provider = {
      ipv4 = "url:http://${webhook.ip}:${toString webhook.port}/${webhook.urlPrefix}/wan-ip";
      ipv6 = "none";
    };

    updateCron = "@every 5m";
    proxied = "false";
    ttl = 1;
  };

  sops.secrets = {
    "cloudflare-ddns" = {
      sopsFile = ../../secrets/host/cloudflare-ddns.yaml;
    };
  };

  systemd.services.cloudflare-ddns = {
    after = [
      "sops-nix.service"
      "network-online.target"
      "webhook.service"
    ];
    wants = [
      "sops-nix.service"
      "network-online.target"
      "webhook.service"
    ];
  };
}
