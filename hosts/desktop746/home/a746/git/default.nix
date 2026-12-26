{ ... }:

{
  imports = [ ../../../../../common/home/git ];

  programs.git = {
    settings = {
      user = {
        name = "Blind Guess Senior";
        email = "Blind-Guess-Senior@blind-guess-senior.cc";
        signingkey = "CD8720799C78D74E4BA36C2540A0FB26CF0EA21F!";
      };

      commit = {
        gpgsign = true;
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
    };
  };
}
