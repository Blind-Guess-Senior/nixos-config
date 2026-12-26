{ ... }:

{
  fileSystems = {
    # KOIXIA RC20 2TB SSD
    "/".options = [ "compress=zstd" ];

    "/nix".options = [
      "compress=zstd"
      "noatime"
    ];

    "/home".options = [ "compress=zstd" ];

    "/data/koixia".options = [ "compress=zstd" ];

    # WDC WD5000AAKX-083CA1 500G HDD
    "/data/wu".options = [
      "compress=zstd"
      "nofail"
    ];

    # Gomos GT400 M.2 SSD120GB
    "/data/gomos".options = [
      "compress=zstd"
      "nofail"
    ];

    # TOPMORE Taurus 500G SSD
    "/data/yi".options = [
      "compress=zstd"
      "nofail"
    ];

    # Seagate ST4000VX015-3CU104 4T HDD
    "/mnt/hao" = {
      device = "/dev/disk/by-uuid/4ECA5571CA5555F5";
      fsType = "ntfs-3g";
      noCheck = true;
      options = [
        "uid=1000"
        "gid=100"
        "dmask=022"
        "fmask=133"
        "windows_names"
        "nofail"
      ];
    };
  };

  systemd.tmpfiles.rules = [
    "z /data 2775 root users -"
    "a+ /data - - - - g:users:rwX,d:g:users:rwX"
    "a+ /data/* - - - - g:users:rwX,d:g:users:rwX"
  ];

  boot.supportedFilesystems = [
    "ntfs-3g"
  ];
}
