{
  input,
  lib,
  config,
  pkgs,
  userSettings,
  ...
}:

let
  cfg = config.modules.xdg;

  # Desktop entry identifiers.
  desktopApps = {
    browser = userSettings.web_browser_desktop;
    video = "mpv.desktop";
    pdf = "sioyek.desktop";
  };

in
{
  options.modules.xdg.enable = lib.mkEnableOption "xdg";

  config = lib.mkIf cfg.enable {
    xdg = {
      enable = true;

      # XDG user directories
      userDirs = {
        enable = true;
        createDirectories = true;
        setSessionVariables = true;

        desktop = "${config.home.homeDirectory}/Desktop";
        documents = "${config.home.homeDirectory}/Documents";
        download = "${config.home.homeDirectory}/Downloads";
        music = "${config.home.homeDirectory}/Music";
        pictures = "${config.home.homeDirectory}/Pictures";
        publicShare = "${config.home.homeDirectory}/Public";
        templates = "${config.home.homeDirectory}/Templates";
        videos = "${config.home.homeDirectory}/Videos";
        projects = "${config.home.homeDirectory}/Projects";
      };

      # Allow screensharing in hyprland
      portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
      };

      # MIME associations
      mimeApps = {
        enable = true;

        defaultApplications = {
          # Browser
          "text/html" = [ desktopApps.browser ];
          "application/xhtml+xml" = [ desktopApps.browser ];
          "x-scheme-handler/http" = [ desktopApps.browser ];
          "x-scheme-handler/https" = [ desktopApps.browser ];

          # Video
          "video/mp4" = [ desktopApps.video ];
          "video/x-matroska" = [ desktopApps.video ];
          "video/webm" = [ desktopApps.video ];
          "video/quicktime" = [ desktopApps.video ];
          "image/gif" = [ desktopApps.video ];

          # PDF
          "application/pdf" = [ desktopApps.pdf ];
        };
      };
    };
  };
}
