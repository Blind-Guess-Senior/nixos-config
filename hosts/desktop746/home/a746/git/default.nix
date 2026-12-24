{ ... }:

{
  imports = [ ../../../../../common/home/git ];

  programs.git = {
    settings = {
      user = {
        name = "Blind Guess Senior";
        email = "Blind-Guess-Senior@blind-guess-senior.cc";
        # signingkey = "1B440AC3239E6C0BDC2032548B77B7825A272CB8!";
      };

      commit = {
        # gpgsign = true;
      };
      gpg = {
        format = "openpgp";
      };
      tag = {
        gpgSign = true;
      };

      credential = {
        helper = "cache --timeout=36000";
      };

      safe = {
        directory = [
          "/etc/nixos"
        ];
      };
    };
  };
}
