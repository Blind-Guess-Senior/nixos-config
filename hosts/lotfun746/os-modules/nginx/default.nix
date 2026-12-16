{ ... }:

{
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedOptimisation = true;
    recommendedGzipSettings = true;

    virtualHosts = {
      "lotfun-pt.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        locations."/" = {
          proxyPass = "http://127.0.0.1:8081/";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header X-Forwarded-Proto https;
            proxy_set_header X-Forwarded-Port 443;
          '';
        };
      };
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "Blind-Guess-Senior@outlook.com";
  };
}
