{ pkgs, ... }:

let
  agyWithProxy = pkgs.writeShellApplication {
    name = "agy";
    runtimeEnv =
      let
        proxyUrl = "http://127.0.0.1:7897";
      in
      {
        HTTP_PROXY = proxyUrl;
        HTTPS_PROXY = proxyUrl;
        http_proxy = proxyUrl;
        https_proxy = proxyUrl;
      };

    text = ''
      exec ${pkgs.lib.getExe pkgs.antigravity-cli} "$@"
    '';
  };
in
{
  home.packages = [ agyWithProxy ];
}
