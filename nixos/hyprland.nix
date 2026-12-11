{
  inputs,
  lib,
  config,
  pkgs,
  systemSettings,
  userSettings,
  ...
}:
let
  cfg = config.home-manager.users.${userSettings.username}.modules.hyprland;
in
{
  # Because home-manager option does not make certain system-level changes. We
  # must enable the Hyprland NixOS module, which makes system-level changes such
  # as adding a desktop session entry.
  programs.hyprland = lib.mkIf cfg.enable {
    enable = true;
    xwayland.enable = true;
    # set the flake package
    package = inputs.hyprland.packages.${systemSettings.system}.hyprland;
    # make sure to also set the portal package, so that they are in sync
    portalPackage = inputs.hyprland.packages.${systemSettings.system}.xdg-desktop-portal-hyprland;
  };
}
