{
  nix = {
    settings = {
      auto-optimise-store = true;
      # enable flakes and more features
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
      ];

      # Enable Hyprland cachix to use its flake without recompiling it everytime
      substituters = [ "https://hyprland.cachix.org" ];
      trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
    };

    gc = {
      # garbage collection
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 15d";
    };

  };

  documentation = {
    dev.enable = true;
    doc.enable = true;
  };
}
