{ config, ... }:

{
  services.cloudflare-ddns = {
    enable = true;
    credentialsFile = config.sops.secrets."cloudflare-ddns".path;
    updateCron = "@every 5m";
    proxied = "false";
    ttl = 1;
  };

  sops.secrets."cloudflare-ddns" = {
    sopsFile = ../../secrets/cloudflare-ddns.yaml;
    restartUnits = [ "cloudflare-ddns.service" ];
  };
}
