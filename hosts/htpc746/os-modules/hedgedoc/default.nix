{ ... }:

{
  imports = [ ../../../../common/os/hedgedoc ];

  services.hedgedoc = {
    settings = {
      domain = "doc.blind-guess-senior.cc";
    };
  };
}
