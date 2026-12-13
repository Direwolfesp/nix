{
  pkgs,
  lib,
  userSettings,
  ...
}:
{
  imports = [
    ./firefox.nix
    ./ghostty.nix
    ./git.nix
    ./gtk.nix
    ./helix.nix
    ./hypr # loads => ./hypr/default.nix
    ./jj.nix
    ./mpv.nix
    ./nixcord.nix
    ./qt.nix
    ./shell # loads => ./shell/default.nix
    ./sioyek.nix
    ./xdg.nix
    ./fastfetch_images.nix
    ./scripts.nix
  ];

  # NOTE: here we can enable/disable each application
  # indepently, maybe based on systemSettings.host

  # Gui Apps
  config.modules.firefox.enable = true;
  config.modules.mpv.enable = true;
  config.modules.nixcord.enable = true;
  config.modules.sioyek.enable = true;
  config.modules.ghostty.enable = true;

  # Cli
  config.modules.git.enable = true;
  config.modules.helix.enable = true;
  config.modules.jujutsu.enable = true;
  config.modules.xdg.enable = true;

  # WM and theming related
  config.modules.qt.enable = true;
  config.modules.gtk.enable = true;
}
