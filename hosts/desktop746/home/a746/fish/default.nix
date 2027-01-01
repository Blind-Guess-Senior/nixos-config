{ ... }:

{
  imports = [ ../../../../../common/home/fish ];

  programs.fish = {
    shellAliases = {
      "bootwindows" = "sudo efibootmgr -n 0001";
    };
  };

  # TODO: generate empty unmanaged ~/.gitconfig
}
