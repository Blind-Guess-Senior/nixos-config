{ config, lib, ... }:

{
  services.cloudflared = {
    enable = true;

    tunnels = {
      "lotfun746" = {
        default = "http_status:404";
        credentialsFile = config.sops.secrets."cloudflared".path;
        ingress = {
          "lotfun-pt.blind-guess-senior.cc" = "http://localhost:80";
        };
      };
    };
  };

  sops.secrets = {
    "cloudflared" = {
      sopsFile = ../../secrets/host/cloudflared.yaml;
    };
  };

  systemd.services."cloudflared-tunnel-lotfun746" = {
    after = [
      "sops-nix.service"
      "network-online.target"
    ];
    wants = [
      "sops-nix.service"
      "network-online.target"
    ];
    environment.TUNNEL_TRANSPORT_PROTOCOL = lib.mkForce "http2";
  };
}
