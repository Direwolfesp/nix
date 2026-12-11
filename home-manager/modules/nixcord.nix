{
  input,
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.modules.nixcord;
in
{
  options = {
    modules.nixcord.enable = lib.mkEnableOption "nixcord";
  };

  #-------------------------------------------------#
  # Docs here: https://flameflag.github.io/nixcord/ #
  #-------------------------------------------------#
  config = lib.mkIf cfg.enable {
    programs.nixcord = {
      enable = true;

      # Choose one mod for Discord.
      discord.vencord.enable = false;
      discord.equicord.enable = false;

      # Also install Vesktop. Disable discord.enable to use Vesktop alone.
      vesktop.enable = false;

      discord.enable = false;

      discord.phoenix = {
        enable = true;
        sunbird = {
          # Use sunbird for plugins
          # enable = true;
          # plugins.myPlugin = ./my_plugin.js;
        };
      };

      config = {
        useQuickCss = true;

        # or use an online theme
        themeLinks = [
          "https://refact0r.github.io/midnight-discord/build/midnight.css"
        ];

        # Vencord plugins
        plugins = {
          fakeNitro.enable = true;
          biggerStreamPreview.enable = true;
          webKeybinds.enable = true;
          quickReply.enable = true;
          volumeBooster.enable = true;
        };
      };
    };
  };
}
