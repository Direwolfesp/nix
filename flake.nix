{
  description = "Nixos configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable"; # i want to try unstable

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord = {
      url = "github:kaylorben/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland.url = "github:hyprwm/Hyprland/v0.57.2";
    hyprcapture = {
      url = "github:gfhdhytghd/HyprCapture";
      inputs.hyprland.follows = "hyprland";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      systemSettings = {
        system = "x86_64-linux"; # Your architecture
        host = "Laptop"; # One of: {Laptop, Desktop}
        hostname = "dire-laptop"; # select your hostname
        timezone = "Europe/Madrid"; # select timezone
        defaultLocale = "en_US.UTF-8"; # select locale
      };

      pkgs = import nixpkgs { system = systemSettings.system; };

      userSettings = {
        # Core
        username = "dire";
        name = "Direwolfesp";
        email = "alvarolg365@gmail.com";

        # Program preferences
        shell = "nushell"; # Default shell, same name as in nixpkgs
        editor = "helix"; # Default editor, same name as in nixpkgs
        term = "ghostty"; # Default terminal, same name as in nixpkgs
        web_browser = "firefox"; # Default browser, same name as in nixpkgs
        web_browser_desktop = "firefox.desktop";

        # Looks
        theme = "uwunicorn"; # Same name as in ./themes/
        font = "JetBrainsMono Nerd Font"; # Font name, same name as in `fc-list : family`
        fontPkg = pkgs.nerd-fonts.jetbrains-mono; # Font package to use
      };

    in
    {
      nixosConfigurations.${systemSettings.hostname} = nixpkgs.lib.nixosSystem rec {
        system = systemSettings.system;

        modules = [
          ./hosts/${systemSettings.host}/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.backupFileExtension = "backup";
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${userSettings.username}.imports = [ ./home-manager/home.nix ];
            home-manager.extraSpecialArgs = specialArgs;
            home-manager.sharedModules = [
              inputs.nixcord.homeModules.nixcord
            ];
          }
        ];

        # pass config variables
        specialArgs = {
          inherit systemSettings;
          inherit userSettings;
          inherit inputs;
        };
      };
    };
}
