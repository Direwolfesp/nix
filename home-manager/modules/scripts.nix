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

  writeShellApp =
    {
      name, # mandatory
      file, # mandatory
      runtimeInputs ? [ ],
      bashOptions ? null,
      excludeShellChecks ? [ ],
    }:
    pkgs.writeShellApplication {
      inherit
        name
        runtimeInputs
        bashOptions
        excludeShellChecks
        ;
      text = (builtins.readFile file);
    };

  scripts = [
    (writeNuScript {
      name = "screenshot-grim";
      file = ../scripts/screenshot-grim.nu;
    })

    (writeNuScript {
      name = "toggle-microphone";
      file = ../scripts/toggle-microphone.nu;
    })

    (writeNuScript {
      name = "volume";
      file = ../scripts/volume.nu;
    })

    (writeNuScript {
      name = "fx";
      file = ../scripts/fx.nu;
    })

    (writeNuScript {
      name = "get_nix_derivations_output";
      file = ../scripts/get_nix_derivations_output.nu;
    })

    # FIXME: declare dependencies 'yt-dlp' and 'libnotify' in a pure way
    (writeNuScript {
      name = "dl-clip";
      file = ../scripts/dl-clip.nu;
    })

    (writeShellApp {
      name = "hyprfreeze";
      file = ../scripts/hyprfreeze.sh;
      bashOptions = [ ]; # disable bash options
      excludeShellChecks = [
        "SC2009"
        "SC2086"
        "SC2046"
      ];
      runtimeInputs = with pkgs; [
        psmisc
        gnugrep
        procps
        jq
        sysvtools
        gawk
        systemd
        ncurses
        libnotify
        util-linux
      ];
    })
  ];
in
{
  config = lib.mkIf cfg.enable {
    home.packages = scripts;
  };
}
