{
  pkgs,
  serpantinum,
  ...
}:

{
  home.username = "daniel";
  home.homeDirectory = "/home/daniel";

  # --- Hyprland (user-side config) -------------------------------------------
  wayland.windowManager.hyprland = {
    enable = true;
    settings = {
      # HiDPI laptop screen: 2x scale
      monitor = ", preferred, auto, 2";

      env = [
        "XCURSOR_SIZE,24"
        "QT_QPA_PLATFORMTHEME,qt5ct"
      ];

      input = {
        kb_layout = "de";
        touchpad = {
          natural_scroll = true;
          tap-to-click = true;
        };
      };

      general = {
        gaps_in = 5;
        gaps_out = 10;
        border_size = 2;
        "col.active_border" = "rgba(89b4faff) rgba(b4befeff) 45deg";
        "col.inactive_border" = "rgba(595959aa)";
      };

      decoration = {
        rounding = 8;
        blur = {
          enabled = true;
          size = 3;
          passes = 1;
        };
      };

      animations.enabled = true;

      exec-once = [
        # Serpantinum desktop shell (Quickshell); entry component is Main.qml
        "quickshell -c serpantinum Main.qml"
      ];

      bind = [
        "SUPER, Return, exec, kitty"
        "SUPER, D, exec, rofi -show drun"
        "SUPER, Q, killactive"
        "SUPER, M, exit"
        "SUPER, left, movefocus, l"
        "SUPER, right, movefocus, r"
        "SUPER, up, movefocus, u"
        "SUPER, down, movefocus, d"
        "SUPER, 1, workspace, 1"
        "SUPER, 2, workspace, 2"
        "SUPER, 3, workspace, 3"
        "SUPER, 4, workspace, 4"
        "SUPER SHIFT, 1, movetoworkspace, 1"
        "SUPER SHIFT, 2, movetoworkspace, 2"
        "SUPER SHIFT, 3, movetoworkspace, 3"
        "SUPER SHIFT, 4, movetoworkspace, 4"
      ];
    };
  };

  # --- Serpantinum via Quickshell ---------------------------------------------
  # The upstream repo is vendored as a flake input (see flake.nix). Its QML
  # entry point lives at src/quickshell/ inside the repo, so we point the
  # quickshell config at that subdirectory — then ~/.config/quickshell/serpantinum
  # contains shell.qml/Main.qml at its root, as quickshell expects.
  programs.quickshell = {
    enable = true;
    package = pkgs.quickshell;
    # configs is an attrset of name -> path; flake inputs are attrsets,
    # so pass the store path via .outPath
    configs = {
      serpantinum = "${serpantinum.outPath}/src/quickshell";
    };
    activeConfig = "serpantinum";
  };

  # --- User packages ------------------------------------------------------------
  home.packages = with pkgs; [
    rofi
    waybar
    swaynotificationcenter
    grim
    slurp
    wl-clipboard
    capitaine-cursors
  ];

  programs.git = {
    enable = true;
    settings = {
      user.name = "daniel";
      user.email = "daniel@example.com"; # TODO: set your real email
      init.defaultBranch = "main";
    };
  };

  programs.fish.enable = true;

  home.stateVersion = "25.05";
}
