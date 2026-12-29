{ pkgs, ... }:

{
  home.username = "daniel";
  home.homeDirectory = "/home/daniel";

  # --- Hyprland (minimal, bar only) -------------------------------------------
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "hyprlang"; # our settings are hyprlang, not lua
    settings = {
      # HiDPI laptop screen: 2x scale
      monitor = ", preferred, auto, 2";

      env = [
        "XCURSOR_SIZE,24"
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
      };

      animations.enabled = true;

      exec-once = [
        "waybar" # the only shell component: a bar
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

  # --- Waybar (the bar) ---------------------------------------------------------
  programs.waybar = {
    enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 28;
        modules-left = [ "hyprland/workspaces" ];
        modules-center = [ "clock" ];
        modules-right = [
          "battery"
          "network"
          "pulseaudio"
        ];
        clock = {
          format = "{:%Y-%m-%d  %H:%M}";
          tooltip-format = "{:%A, %d. %B %Y}";
        };
        battery = {
          format = "{icon} {capacity}%";
          format-icons = [
            "󰁺"
            "󰁻"
            "󰁼"
            "󰁽"
            "󰁾"
            "󰁿"
            "󰂀"
            "󰂁"
            "󰂂"
            "󰁹"
          ];
        };
        network = {
          format-wifi = "󰤨 {essid}";
          format-ethernet = "󰈀 {ipaddr}";
          format-disconnected = "󰤭 offline";
        };
        pulseaudio = {
          format = "󰕾 {volume}%";
          format-muted = "󰖁 muted";
        };
      };
    };
  };

  # --- Minimal user packages ------------------------------------------------------
  home.packages = with pkgs; [
    rofi # app launcher (SUPER+D)
    waybar
    wl-clipboard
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
