{ ... }:

{
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    recommendedOptimisation = true;
    recommendedGzipSettings = true;

    virtualHosts = {
      "blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        locations."/" = {
          extraConfig = ''
            proxy_set_header X-Forwarded-Proto https;
            return 301 https://www.blind-guess-senior.cc;
          '';
        };
      };
      "bt.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        locations."/" = {
          proxyPass = "http://127.0.0.1:8080/";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header X-Forwarded-Proto https;
            proxy_set_header X-Forwarded-Port 443;
          '';
        };
      };
      "git.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        locations."/" = {
          proxyPass = "http://127.0.0.1:7920/";
          proxyWebsockets = true;
          extraConfig = ''
            client_max_body_size 50m;
            client_body_timeout 300s;
            proxy_send_timeout 300s;
            proxy_read_timeout 300s;
            send_timeout 300s;
          '';
        };
      };
      "library.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        locations."/" = {
          proxyPass = "http://127.0.0.1:8083/";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header X-Forwarded-Proto https;
            proxy_set_header X-Forwarded-Port 443;
            client_max_body_size  1024M;
          '';
        };
      };
      "pt.blind-guess-senior.cc" = {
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
      "doc.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        locations."/" = {
          proxyPass = "http://127.0.0.1:8084/";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header X-Forwarded-Proto https;
            proxy_set_header X-Forwarded-Port 443;
            proxy_set_header Host $host;
          '';
        };
      };

      "firefly.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        # No proxyPass no root，firefly-iii's enableNginx do everything (like PHP-FPM rules)
        extraConfig = ''
          client_max_body_size 64M;
        '';
      };
      "pim.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        locations."/" = {
          proxyPass = "http://127.0.0.1:8085/";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header X-Forwarded-Proto https;
            proxy_set_header X-Forwarded-Port 443;
            proxy_set_header Host $host;
          '';
        };
      };

      "oneday.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        root = "/srv/www/oneday";
        locations."/" = {
          proxyWebsockets = true;
          tryFiles = "$uri $uri/ =404";
        };
      };
      "www.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;
        root = "/srv/www/blind-guess-senior.cc";
        locations."/" = {
          proxyWebsockets = true;
          tryFiles = "$uri $uri/ =404";
        };
      };
    };

    virtualHosts = {
      "library.htpc.blind-guess-senior.cc" = {
        forceSSL = false;
        enableACME = false;

        listen = [
          {
            addr = "[::]";
            port = 45600;
            ssl = false;
          }
        ];

        locations."/" = {
          proxyPass = "http://127.0.0.1:8083/";
          proxyWebsockets = true;
          extraConfig = ''
            client_max_body_size  1024M;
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
