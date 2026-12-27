{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.firefox = {
    enable = true;

    languagePacks = [
      "en-US"
      "zh-CN"
    ];

    nativeMessagingHosts = [ pkgs.kdePackages.plasma-browser-integration ];

    policies = {
      AppAutoUpdate = false;
      BackgroundAppUpdate = false;

      DefaultDownloadDirectory = "${config.home.homeDirectory}/Downloads";

      DontCheckDefaultBrowser = true;

      # DisableAccounts = true;
      # DisableFirefoxAccounts = true;
      DisableFirefoxScreenshots = true;

      DisplayBookmarksToolbar = "always"; # alternatives: "always", "never" or "newtab"
      DisplayMenuBar = "always"; # alternatives: "always", "never" or "default-on" "default-off"

      DisableMasterPasswordCreation = true;

      SearchBar = "unified"; # alternative: "separate"

      ExtensionSettings = {
        "*".installation_mode = "allowed"; # blocks all addons except the ones specified below
        # uBlock Origin:
        "uBlock0@raymondhill.net" = {
          installation_mode = "force_installed";
          private_browsing = true;
        };
        # Bitwarden
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
          installation_mode = "force_installed";
          private_browsing = true;
        };
        # Plasma Desktop Integration
        "plasma-browser-integration@kde.org" = {
          installation_mode = "force_installed";
          private_browsing = true;
        };
        # Copy Page Title
        "copy-page-title@yourdomain.com" = {
          installation_mode = "force_installed";
          private_browsing = true;
        };
        # ReadFrog
        "{bd311a81-4530-4fcc-9178-74006155461b}" = {
          installation_mode = "force_installed";
          private_browsing = true;
        };
        # Auto Tab Discard
        "{c2c003ee-bd69-42a2-b0e9-6f34222cb046}" = {
          installation_mode = "force_installed";
          private_browsing = true;
        };
      };
    };

    profiles = {
      "default" = {
        id = 0;
        path = config.home.username;

        settings = {
          "app.normandy.first_run" = true;
          "browser.aboutwelcome.enabled" = true;

          "browser.ai.control.sidebarChatbot" = "blocked";

          "browser.bookmarks.addedImportButton" = false;

          "browser.download.alwaysOpenPanel" = true;
          "browser.download.autohideButton" = false;

          "browser.link.open_newwindow" = 3;

          "browser.ml.chat.enabled" = false;
          "browser.ml.chat.page" = false;

          "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
          "browser.newtabpage.activity-stream.feeds.snippets" = false;
          "browser.newtabpage.activity-stream.section.highlights.includePocket" = false;
          "browser.newtabpage.activity-stream.section.highlights.includeBookmarks" = false;
          "browser.newtabpage.activity-stream.section.highlights.includeDownloads" = false;
          "browser.newtabpage.activity-stream.section.highlights.includeVisited" = false;

          # auto unload
          "browser.tabs.unloadOnLowMemory" = true;
          "browser.low_commit_space_threshold_mb" = 1024;
          "browser.tabs.min_inactive_duration_before_unload" = 900000;

          "browser.tabs.tabmanager.enabled" = false;

          "browser.urlbar.trustPanel.breachAlerts" = false;

          "datareporting.usage.uploadEnabled" = false;

          "intl.accept_languages" = "en-us,en,zh-cn,zh";

          "privacy.globalprivacycontrol.enabled" = true;

          "security.enterprise_roots.enabled" = false;

          "sidebar.verticalTabs" = true;
          "sidebar.verticalTabs.dragToPinPromo.dismissed" = true;

          "signon.firefoxRelay.feature" = "disabled";
          "signon.management.page.breach-alerts.enabled" = false;
        };

        search = {
          default = "ddg";
          privateDefault = "ddg";

          # force = true;

          engines = {
            nix-packages = {
              name = "Nix Packages";
              urls = [
                {
                  template = "https://search.nixos.org/packages";
                  params = [
                    {
                      name = "type";
                      value = "packages";
                    }
                    {
                      name = "channel";
                      value = "unstable";
                    }
                    {
                      name = "query";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];

              icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
              definedAliases = [
                "@np"
                "@nixpkg"
              ];
            };

            nix-package-options = {
              name = "Nix Package Options";
              urls = [
                {
                  template = "https://search.nixos.org/options";
                  params = [
                    {
                      name = "type";
                      value = "options";
                    }
                    {
                      name = "channel";
                      value = "unstable";
                    }
                    {
                      name = "query";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];

              icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
              definedAliases = [
                "@no"
                "@nixopt"
              ];
            };

            noogle = {
              name = "Noogle";
              urls = [
                {
                  template = "https://noogle.dev/q/";
                  params = [
                    {
                      name = "type";
                      value = "q";
                    }
                    {
                      name = "term";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];

              icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
              definedAliases = [
                "noogle"
              ];
            };

            nixos-wiki = {
              name = "NixOS Wiki";
              urls = [ { template = "https://wiki.nixos.org/w/index.php?search={searchTerms}"; } ];
              iconMapObj."16" = "https://wiki.nixos.org/favicon.ico";
              definedAliases = [ "@nw" ];
            };

            # bing.metaData.hidden = true;
            google.metaData.alias = "@g"; # builtin engines only support specifying one additional alias
          };

          order = [
            "ddg"
            "bing"
            "google"
          ];
        };

        # bookmarks = {
        #   force = true;
        #   settings = builtins.fromJSON (builtins.readFile ./bookmarks.json);
        # };
      };
    };
  };

  # Allow firefox create profiles
  home.file."${config.programs.firefox.configPath}/profiles.ini".enable = lib.mkForce false;
  home.activation.initFirefoxProfilesIni = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      ini="${config.home.homeDirectory}/${config.programs.firefox.configPath}/profiles.ini"
      if [ ! -e "$ini" ]; then
        mkdir -p "$(dirname "$ini")"
        cat > "$ini" <<'EOF'
    [General]
    StartWithLastProfile=1
    Version=2

    [Profile0]
    Default=1
    IsRelative=1
    Name=default
    Path=${config.home.username}
    EOF
      fi
  '';
}
