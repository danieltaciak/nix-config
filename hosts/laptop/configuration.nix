{
  config,
  pkgs,
  zen-browser,
  ...
}:

{
  imports = [
    # REPLACE THIS STUB on the target machine:
    #   nixos-generate-config --root /mnt
    # and copy the generated hardware-configuration.nix over this file.
    ./hardware-configuration.nix
  ];

  # --- Boot ---------------------------------------------------------------
  # BIOS/GRUB by default; switch to systemd-boot + EFI if you install UEFI:
  #   boot.loader.systemd-boot.enable = true;
  #   boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/vda"; # VM uses virtio disk

  # --- Networking ---------------------------------------------------------
  networking.hostName = "laptop";
  networking.networkmanager.enable = true;

  # SSH access (for remote maintenance)
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };

  # --- Locale / timezone / keyboard ---------------------------------------
  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8"; # system language stays English; keyboard is de
  i18n.supportedLocales = [
    "en_US.UTF-8/UTF-8"
    "de_DE.UTF-8/UTF-8"
  ];
  console.keyMap = "de";
  services.xserver.xkb = {
    layout = "de";
    variant = "";
  };

  # --- User ---------------------------------------------------------------
  users.users.daniel = {
    isNormalUser = true;
    description = "daniel";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    initialPassword = "changeme"; # change after first login: passwd
    shell = pkgs.fish;
  };

  # --- Hyprland (Wayland) ---------------------------------------------------
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    # installs the hyprland-uwsm.desktop session entry uwsm needs
    withUWSM = true;
  };

  # uwsm: session manager — launching Hyprland directly is discouraged
  programs.uwsm.enable = true;

  # Wrapper so greetd/tuigreet doesn't mangle uwsm's arguments
  let
    startHyprlandUwsm = pkgs.writeShellScript "start-hyprland-uwsm" ''
      exec ${pkgs.uwsm}/bin/uwsm start hyprland-uwsm.desktop
    '';
  in
  # Login via greetd/tuigreet, launching Hyprland through uwsm.
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd ${startHyprlandUwsm}";
        user = "greeter";
      };
    };
  };

  # Portals for screen sharing, file dialogs, etc.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # --- Audio ----------------------------------------------------------------
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # --- Bluetooth --------------------------------------------------------------
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # --- Laptop power management (TLP) -----------------------------------------
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_BOOST_ON_BAT = 0;
      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 80; # keeps battery healthy on daily use
    };
  };

  # --- AMD graphics ------------------------------------------------------------
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # --- Daily-use packages -------------------------------------------------------
  environment.systemPackages = with pkgs; [
    vim
    git
    curl
    wget
    htop
    firefox
    zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default # Zen Browser (community flake, official binary)
    kitty # terminal used by Hyprland
  ];

  programs.fish.enable = true;

  # Allow Hyprland etc. to run via the greetd-launched session
  security.polkit.enable = true;

  # Don't wait for network at boot on a laptop
  systemd.services.NetworkManager-wait-online.enable = false;

  system.stateVersion = "25.05";
}
