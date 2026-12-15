{ pkgs, ... }:

{
  imports = [
    ../default.nix
  ];

  programs.nix-ld.libraries = with pkgs; [
    # Desktop integration
    networkmanager
    zenity
    dconf
    dbus-glib
    libcanberra

    # needed to run unity
    gtk3
    libnotify
    gsettings-desktop-schemas
    # https://github.com/NixOS/nixpkgs/issues/72282
    # https://github.com/NixOS/nixpkgs/blob/2e87260fafdd3d18aa1719246fd704b35e55b0f2/pkgs/applications/misc/joplin-desktop/default.nix#L16
    # log in /home/leo/.config/unity3d/Editor.log
    # it will segfault when opening files if you don’t do:
    # export XDG_DATA_DIRS=/nix/store/0nfsywbk0qml4faa7sk3sdfmbd85b7ra-gsettings-desktop-schemas-43.0/share/gsettings-schemas/gsettings-desktop-schemas-43.0:/nix/store/rkscn1raa3x850zq7jp9q3j5ghcf6zi2-gtk+3-3.24.35/share/gsettings-schemas/gtk+3-3.24.35/:$XDG_DATA_DIRS
    # other issue: (Unity:377230): GLib-GIO-CRITICAL **: 21:09:04.706: g_dbus_proxy_call_sync_internal: assertion 'G_IS_DBUS_PROXY (proxy)' failed
    # The paths above are historical examples. Use the installed schema directories.

    # Application runtime
    nspr
    nss

    # Peripheral devices
    cups
    libusb1
  ];
}
