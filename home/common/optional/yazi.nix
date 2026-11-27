{ pkgs, ... }:

{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;

    # Extra tools the previewers/plugins shell out to. The wrapper already
    # carries file, jq, poppler, ffmpeg, fd, rg, fzf, zoxide, imagemagick,
    # chafa and resvg, so only the ones our plugins need are added here.
    extraPackages = with pkgs; [
      glow
      duckdb
      mediainfo
      ouch
      lazygit
      sshfs
      wl-clipboard
    ];

    plugins = with pkgs.yaziPlugins; {
      inherit
        git
        piper
        duckdb
        mediainfo
        bookmarks
        toggle-pane
        smart-enter
        lazygit
        yafg
        sshfs
        time-travel
        wl-clipboard
        ;
    };

    initLua = ../../../yazi/init.lua;

    settings = {
      plugin = {
        # Previewers render the file, preloaders warm the image cache so the
        # preview appears without a delay. Both must name the same rule.
        prepend_previewers = [
          # glow.yazi is deprecated and uses a Lua Command API removed in
          # yazi 26.5.6; piper invokes the glow CLI through a shell instead.
          {
            url = "*.md";
            run = "piper -- CLICOLOR_FORCE=1 glow -w=$w -s=dark \"$1\"";
          }
          {
            url = "*.{csv,tsv}";
            run = "duckdb";
          }
          {
            url = "*.{json,parquet,xlsx,db,duckdb}";
            run = "duckdb";
          }
          # Metadata for media files only; image previews stay with yazi's
          # built-in kitty-native image previewer.
          {
            mime = "{audio,video}/*";
            run = "mediainfo";
          }
        ];
        prepend_preloaders = [
          {
            url = "*.{csv,tsv}";
            run = "duckdb";
            multi = false;
          }
          {
            url = "*.{json,parquet,xlsx}";
            run = "duckdb";
            multi = false;
          }
          {
            mime = "{audio,video}/*";
            run = "mediainfo";
          }
        ];

        # git.yazi's linemode fetcher: both the root and its children.
        prepend_fetchers = [
          {
            url = "*";
            run = "git";
            group = "git";
          }
          {
            url = "*/";
            run = "git";
            group = "git";
          }
        ];
      };

      mgr = {
        show_hidden = true;
        sort_dir_first = true;
      };
    };

    keymap.mgr.prepend_keymap = [
      {
        on = "l";
        run = "plugin smart-enter";
        desc = "Enter directory or open file";
      }
      {
        on = "T";
        run = "plugin toggle-pane max-preview";
        desc = "Maximize or restore preview";
      }
      {
        on = "B";
        run = "plugin bookmarks save";
        desc = "Save bookmark";
      }
      {
        on = "'";
        run = "plugin bookmarks jump";
        desc = "Jump to bookmark";
      }
      {
        on = [
          "B"
          "d"
        ];
        run = "plugin bookmarks delete";
        desc = "Delete bookmark";
      }
      {
        on = [
          "g"
          "i"
        ];
        run = "plugin lazygit";
        desc = "Open lazygit";
      }
      {
        on = [
          "F"
          "G"
        ];
        run = "plugin yafg";
        desc = "Search with rg + fzf";
      }
      {
        on = [
          "M"
          "s"
        ];
        run = "plugin sshfs -- menu";
        desc = "SSHFS mount menu";
      }
      {
        on = [
          "z"
          "h"
        ];
        run = "plugin time-travel prev";
        desc = "Previous btrfs snapshot";
      }
      {
        on = [
          "z"
          "l"
        ];
        run = "plugin time-travel next";
        desc = "Next btrfs snapshot";
      }
      {
        on = "<C-y>";
        run = [ "plugin wl-clipboard" ];
        desc = "Copy yanked path to Wayland clipboard";
      }
    ];
  };
}
