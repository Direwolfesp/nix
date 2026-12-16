{ pkgs, ... }:
{
  # Here the ones that no require explicit config,
  # the rest are either managed by home-manager program.enable option
  # or if they are system packages.
  home.packages = with pkgs; [
    # CLI
    fastfetch
    jq
    fd
    bat
    ouch
    ripgrep
    nvtop
    btop
    tokei
    tealdeer
    eza
    nh
    socat
    dust
    libqalculate
    zellij
    lazygit
    autojump
    yt-dlp

    # GUI
    xournalpp
    pear-desktop
    zed-editor
    smile
    libreoffice-qt
    jellyfin-desktop

    # audio
    pulseaudioFull
    playerctl
  ];
}
