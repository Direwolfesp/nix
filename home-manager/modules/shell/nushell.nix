{
  input,
  lib,
  config,
  pkgs,
  userSettings,
  ...
}:
let
  cfg = config.modules.nushell;

  editorPkg =
    if pkgs ? "${userSettings.editor}" then
      pkgs.${userSettings.editor}
    else
      throw "Provided editor '${userSettings.editor}' not found in nixpkgs.";
in
{
  options = {
    modules.nushell.enable = lib.mkEnableOption "nushell";
  };

  config = lib.mkIf cfg.enable {
    programs.nushell = {
      enable = true;

      # load home.sessionVariables into env.nu
      loadSessionVariables = true;

      extraEnv = /* nu */ ''
        $env.CARAPACE_BRIDGES = 'zsh,fish,bash,inshellisense' # optional    
        $env.CARAPACE_MATCH = "1" # case insensitive
        # Tell man to use bat as pager for coloring and theming.
        $env.MANPAGER = 'nu --no-config-file --no-std-lib --stdin -c "ansi strip | bat -p -l man --theme gruvbox-dark"'
      '';

      # Keybindings
      # NOTE: Avoid using 'setting.keybinds'
      # as it will override the default ones
      extraConfig = /* nu */ ''
        $env.config.keybindings ++= [
            # Reloads the shell 
            { 
              name: reload_config
              modifier: none
              keycode: f5
              mode: [emacs vi_normal vi_insert]
              event: {
                send: executehostcommand,
                cmd: $"clear;source '($nu.config-path)';print 'Config reloaded.\n'"
              }
            }
          ]
      '';

      # specific aliases for nushell
      shellAliases = {
        fg = "job unfreeze";
        "job killall" = "do { job list | each { |j| job kill $j.id } }";
        cal = "cal --week-start mo";

        # used to create nix SRI hashes for resources
        get_nix_hash = ''
          do { |url|
            nix store prefetch-file --hash-type sha256 --json $url | from json | get hash
          }'';

        # Man page fuzzy picker
        m = ''
           do {
            let input = man -k . | decode | lines | input list --fuzzy
            if ($input | is-empty) {
              return
            }
            let out = $input | split row ' '
            let name = $out.0
            let num = $out.1 | str substring 1..(-2)
            man $num $name | bat -l man -p --theme gruvbox-dark
          }
        '';
      };

      # Corresponds to $env.config
      settings = {
        completions.algorithm = "fuzzy";
        highlight_resolved_externals = true;
        buffer_editor = lib.getExe editorPkg;
        edit_mode = "vi";

        # enable ls icons
        hooks.display_output = "if (term size).columns >= 100 { table -e --icons } else { table --icons }";

        abbreviations = {
          videos = "${config.home.homeDirectory}/Videos";
          memes = "${config.home.homeDirectory}/Videos/memes";
        };
      };
    };
  };
}
