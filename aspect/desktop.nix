{ pkgs, lib, ... }: {
  # Enable the GNOME DM and DE.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  environment.gnome.excludePackages = with pkgs; [
    # Not used
    gnome-disk-utility # Disks
    gnome-font-viewer # Fonts
    gnome-maps
    gnome-music
    gnome-tour
    gnome-connections
    gnome-console # In favor of kitty
    gnome-software # In favor of Bazaar and Firmware
    epiphany # In favor of Zen
    showtime # In favor of Celluloid
    baobab # Disk Usage Analyzer
    simple-scan # Document Scanner
    decibels # Audio Player
    yelp # Help

    # Available directly from GNOME on Flatpak
    gnome-calculator
    papers # Document Viewer
  ];

  # For Chromium-based program to use Wayland natively instead of XWayland
  # NOTE: this cause bugs, but so far it's bearable
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Enable the X11 windowing system.
  # services.xserver.enable = true;
  services.gvfs.enable = true;
  services.udev.packages = [ pkgs.gnome-settings-daemon ];

  # Add an "Open in Terminal" entry that launches Kitty instead.
  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "kitty";
  };

  # Fonts: nerd-fonts
  fonts.packages = builtins.filter lib.attrsets.isDerivation (
    builtins.attrValues pkgs.nerd-fonts
  );
}
