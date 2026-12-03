# firefox - Firefox browser with extensions

{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.firefox = {
    enable = true;

    languagePacks = [
      "zh-CN"
      "en-US"
    ];

    policies = {
      # Updates & Background Services
      AppAutoUpdate = false;
      BackgroundAppUpdate = false;

      # Feature Disabling
      DisableFirefoxStudies = true;
      DisableFirefoxAccounts = true;
      DisableMasterPasswordCreation = true;
      DisableProfileImport = true;
      DisableProfileRefresh = true;
      DisableSetDesktopBackground = true;
      DisablePocket = true;
      DisableTelemetry = true;
      DisableFormHistory = true;
      DisablePasswordReveal = true;

      # Access Restrictions
      BlockAboutConfig = false;
      BlockAboutProfiles = true;
      BlockAboutSupport = true;

      # UI and Behavior
      DisplayMenuBar = "never";
      DontCheckDefaultBrowser = true;
      OfferToSaveLogins = false;
      DefaultDownloadDirectory = "${config.home.homeDirectory}/Downloads";
    };

    profiles.default = {
      id = 0;
      isDefault = true;

      extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
        ublock-origin
        bitwarden
        cookie-editor
        hacktools
        noscript
        floccus
        pywalfox
      ];

      search = {
        force = true;
        default = "ddg";
        privateDefault = "ddg";

        engines = {
          "Nix Packages" = {
            urls = [
              {
                template = "https://search.nixos.org/packages";
                params = [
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
            definedAliases = [ "@np" ];
          };

          "Nix Options" = {
            urls = [
              {
                template = "https://search.nixos.org/options";
                params = [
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
            definedAliases = [ "@no" ];
          };

          "NixOS Wiki" = {
            urls = [
              {
                template = "https://wiki.nixos.cn/w/index.php";
                params = [
                  {
                    name = "search";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            definedAliases = [ "@nw" ];
          };
        };
      };

      settings = {
        # Hide the bookmarks toolbar; Ctrl+Shift+B toggles it back on demand.
        "browser.toolbars.bookmarks.visibility" = "never";

        # Clean new tab page: no sponsored tiles or frequently-visited sites.
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
        "browser.newtabpage.activity-stream.feeds.topsites" = false;
        "browser.newtabpage.activity-stream.feeds.section.topstories" = false;

        # HTTPS only mode
        "dom.security.https_only_mode" = true;

        # Disable password manager
        "signon.rememberSignons" = false;
        "signon.autofillForms" = false;
        "signon.autofillForms.http" = false;
      };
    };
  };

  home.sessionVariables = {
    BROWSER = "firefox";
    MOZ_USE_XINPUT2 = "1";
  };

  # Pywalfox reads the pywal-standard path, while DMS writes its own file so
  # it never clobbers a real pywal palette. Link them once per generation;
  # the target is rewritten by DMS on every wallpaper/theme change.
  home.activation.linkDmsPywalfoxColors = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    mkdir -p "$HOME/.cache/wal"
    ln -sfn "$HOME/.cache/wal/dank-pywalfox.json" "$HOME/.cache/wal/colors.json"
  '';
}
