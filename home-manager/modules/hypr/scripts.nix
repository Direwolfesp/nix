{
  lib,
  config,
  pkgs,
  ...
}:

let
  cfg = config.modules.hyprland;

  writeNuScript =
    { name, file }:
    pkgs.writers.writeNuBin name (builtins.readFile file);

  writeBashScript =
    { name, file }:
    pkgs.writers.writeBashBin name (builtins.readFile file);

  scriptsPkgs = [
    (writeNuScript {
      name = "screenshot-grim";
      file = ./scripts/screenshot-grim.nu;
    })

    (writeNuScript {
      name = "toggle-microphone";
      file = ./scripts/toggle-microphone.nu;
    })

    (writeNuScript {
      name = "volume";
      file = ./scripts/volume.nu;
    })

    (writeNuScript {
      name = "fx";
      file = ./scripts/fx.nu;
    })

    (writeBashScript {
      name = "hyprfreeze";
      file = ./scripts/hyprfreeze.sh;
    })
  ];
in
{
  config = lib.mkIf cfg.enable {
    home.packages = scriptsPkgs;
  };
}
