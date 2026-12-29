{ lib, pkgs, ... }:

let
  # Hyprland 0.57 dropped the hyprlang (.conf) format: it reads hyprland.lua only.
  # So the HM module must generate Lua (configType = "lua"), and settings map to
  # `hl.<name>(...)` calls. Dispatchers are raw Lua, hence mkLuaInline.
  lua = lib.generators.mkLuaInline;

  # keybind helper: bind "SUPER + Return" "hl.dsp.exec_cmd(\"kitty\")"
  bind = keys: dispatch: {
    _args = [
      keys
      (lua dispatch)
    ];
  };

  workspaceBinds = lib.concatMap (n: [
    (bind "SUPER + ${toString n}" "hl.dsp.focus({ workspace = ${toString n} })")
    (bind "SUPER + SHIFT + ${toString n}" "hl.dsp.window.move({ workspace = ${toString n} })")
  ]) [ 1 2 3 4 ];
in

{
  home.username = "daniel";
  home.homeDirectory = "/home/daniel";

  # --- Hyprland (minimal, bar only) -------------------------------------------
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua"; # Hyprland 0.57+ reads hyprland.lua, not hyprland.conf
    # uwsm already owns the systemd session. Leaving HM's integration on makes it
    # emit a start hook that runs `systemctl --user stop hyprland-session.target`,
    # which tears the compositor's unit down -> clean `exit 0` back to the greeter.
    systemd.enable = false;
    settings = {
      # HiDPI laptop screen: 2x scale
      monitor = {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 2;
      };

      env = [
        {
          _args = [
            "XCURSOR_SIZE"
            "24"
          ];
        }
        {
          _args = [
            "HYPRCURSOR_SIZE"
            "24"
          ];
        }
      ];

      config = {
        input = {
          kb_layout = "de";
          touchpad = {
            natural_scroll = true;
            tap_to_click = true;
          };
        };

        general = {
          gaps_in = 5;
          gaps_out = 10;
          border_size = 2;
          col = {
            active_border = {
              colors = [
                "rgba(89b4faff)"
                "rgba(b4befeff)"
              ];
              angle = 45;
            };
            inactive_border = "rgba(595959aa)";
          };
        };

        decoration = {
          rounding = 8;
        };

        animations = {
          enabled = true;
        };
      };

      # exec-once equivalent in the Lua config: a start hook.
      # (HM's lua mode reserves `exec-once` for systemd integration only.)
      # Absolute path: the bar must not depend on the session PATH under uwsm.
      on = {
        _args = [
          "hyprland.start"
          (lua ''
            function()
              hl.exec_cmd("${lib.getExe pkgs.waybar}")
            end
          '')
        ];
      };

      bind = [
        (bind "SUPER + Return" ''hl.dsp.exec_cmd("kitty")'')
        (bind "SUPER + D" ''hl.dsp.exec_cmd("rofi -show drun")'')
        (bind "SUPER + Q" "hl.dsp.window.close()")
        (bind "SUPER + M" "hl.dsp.exit()")
        (bind "SUPER + left" ''hl.dsp.focus({ direction = "left" })'')
        (bind "SUPER + right" ''hl.dsp.focus({ direction = "right" })'')
        (bind "SUPER + up" ''hl.dsp.focus({ direction = "up" })'')
        (bind "SUPER + down" ''hl.dsp.focus({ direction = "down" })'')
      ] ++ workspaceBinds;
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
