{ lib, pkgs, zen-browser, ... }:

let
  # fed in via home-manager.extraSpecialArgs in flake.nix
  zen = zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # Hyprland 0.57+ reads hyprland.lua only: settings map to `hl.<name>(...)`
  # calls and dispatchers are raw Lua, hence mkLuaInline.
  lua = lib.generators.mkLuaInline;

  # bind "SUPER + Q" "hl.dsp.window.close()"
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

  wallpaper = ./wallpapers/great_wave_of_kanagawa.jpg;

  # One hyprland.start hook launches the whole session. These programs are all
  # started explicitly rather than through HM systemd units: those hook into
  # wayland.systemd.target, which is unreliable now that uwsm drives the session.
  sessionStart = lua ''
    function()
      hl.exec_cmd("${lib.getExe pkgs.waybar}")
      hl.exec_cmd("${lib.getExe pkgs.mako}")
      hl.exec_cmd("${pkgs.wl-clipboard}/bin/wl-paste --watch ${lib.getExe pkgs.cliphist} store")
      hl.exec_cmd("${lib.getExe pkgs.swaybg} -i ${wallpaper} -m fill")
    end
  '';
in

{
  home.username = "daniel";
  home.homeDirectory = "/home/daniel";

  # --- Hyprland ---------------------------------------------------------------
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    # uwsm owns the systemd session. With HM's integration on, it emits a hook
    # running `systemctl --user stop hyprland-session.target`, which tears the
    # compositor unit down -> clean `exit 0` straight back to the greeter.
    systemd.enable = false;
    settings = {
      # highres picks 2560x1600 in the VM and the native panel on real hardware.
      # At scale 2 that is 1280x800 logical.
      monitor = {
        output = "";
        mode = "highres";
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
          # Monochrome: light grey fading to mid grey.
          col = {
            active_border = {
              colors = [
                "rgba(d0d0d0ff)"
                "rgba(707070ff)"
              ];
              angle = 45;
            };
            inactive_border = "rgba(4a4a4aaa)";
          };
        };

        decoration = {
          rounding = 8;
        };

        animations = {
          enabled = true;
        };

        dwindle = {
          preserve_split = true;
        };

        # swaybg owns the background; don't draw Hyprland's mascot wallpaper.
        misc = {
          force_default_wallpaper = 0;
        };
      };

      on = {
        _args = [
          "hyprland.start"
          sessionStart
        ];
      };

      bind = [
        (bind "SUPER + T" ''hl.dsp.exec_cmd("${lib.getExe pkgs.kitty}")'')
        (bind "SUPER + B" ''hl.dsp.exec_cmd("${zen}/bin/zen-beta")'')
        (bind "SUPER + space" ''hl.dsp.exec_cmd("${lib.getExe pkgs.fuzzel}")'')
        (bind "SUPER + Q" "hl.dsp.window.close()")
        (bind "SUPER + M" "hl.dsp.exit()")
        (bind "SUPER + F" "hl.dsp.window.fullscreen()")
        (bind "SUPER + SHIFT + space" ''hl.dsp.window.float({ action = "toggle" })'')
        (bind "SUPER + L" ''hl.dsp.exec_cmd("${lib.getExe pkgs.hyprlock}")'')
        (bind "SUPER + SHIFT + R" "hl.dsp.reload_config()")

        # clipboard history (fuzzel dmenu + cliphist)
        (bind "SUPER + V" ''
          hl.dsp.exec_cmd([[sh -c '${lib.getExe pkgs.cliphist} list | ${lib.getExe pkgs.fuzzel} --dmenu | ${lib.getExe pkgs.cliphist} decode | ${pkgs.wl-clipboard}/bin/wl-copy']])
        '')

        # region screenshot: save to ~/Pictures/Screenshots and copy to clipboard
        (bind "SUPER + SHIFT + S" ''
          hl.dsp.exec_cmd([[sh -c 'd="$HOME/Pictures/Screenshots"; mkdir -p "$d"; f="$d/$(date +%F_%H-%M-%S).png"; ${lib.getExe pkgs.grim} -g "$(${lib.getExe pkgs.slurp})" "$f" && ${pkgs.wl-clipboard}/bin/wl-copy < "$f"']])
        '')

        # focus, swap and resize with the arrow keys
        (bind "SUPER + left" ''hl.dsp.focus({ direction = "left" })'')
        (bind "SUPER + right" ''hl.dsp.focus({ direction = "right" })'')
        (bind "SUPER + up" ''hl.dsp.focus({ direction = "up" })'')
        (bind "SUPER + down" ''hl.dsp.focus({ direction = "down" })'')

        (bind "SUPER + SHIFT + left" ''hl.dsp.window.swap({ direction = "l" })'')
        (bind "SUPER + SHIFT + right" ''hl.dsp.window.swap({ direction = "r" })'')
        (bind "SUPER + SHIFT + up" ''hl.dsp.window.swap({ direction = "u" })'')
        (bind "SUPER + SHIFT + down" ''hl.dsp.window.swap({ direction = "d" })'')

        (bind "SUPER + CTRL + left" ''hl.dsp.window.resize({ x = -10, y = 0, relative = true })'')
        (bind "SUPER + CTRL + right" ''hl.dsp.window.resize({ x = 10, y = 0, relative = true })'')
        (bind "SUPER + CTRL + up" ''hl.dsp.window.resize({ x = 0, y = -10, relative = true })'')
        (bind "SUPER + CTRL + down" ''hl.dsp.window.resize({ x = 0, y = 10, relative = true })'')
      ] ++ workspaceBinds;
    };
  };

  # --- Waybar: flat, full width, monochrome -----------------------------------
  programs.waybar = {
    enable = true;
    # systemd integration stays off (its default); the sessionStart hook owns
    # waybar so there is exactly one bar and no dependency on session targets.
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 28;
        spacing = 0;
        modules-left = [ "hyprland/workspaces" ];
        modules-center = [ "clock" ];
        modules-right = [
          "hyprland/language"
          "cpu"
          "memory"
          "temperature"
          "pulseaudio"
          "network"
          "battery"
        ];

        "hyprland/workspaces" = {
          format = "{name}";
          on-click = "activate";
        };

        "hyprland/language" = {
          format = " {short}";
        };

        clock = {
          format = "{:%H:%M}";
          tooltip-format = "{:%A, %d. %B %Y}";
        };

        cpu = {
          format = " {usage}%";
          interval = 5;
        };

        memory = {
          format = " {percentage}%";
          interval = 5;
        };

        temperature = {
          format = " {temperatureC}°";
          critical-threshold = 80;
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = " mute";
          format-icons = [
            ""
            ""
            ""
          ];
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        network = {
          format-wifi = " {essid}";
          format-ethernet = " eth";
          format-disconnected = " offline";
          tooltip-format = "{ifname}";
        };

        battery = {
          format = "{icon} {capacity}%";
          format-charging = " {capacity}%";
          format-icons = [
            ""
            ""
            ""
            ""
            ""
          ];
          states = {
            warning = 30;
            critical = 15;
          };
        };
      };
    };

    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font", monospace;
        font-size: 12px;
        border: none;
        border-radius: 0;
        min-height: 0;
      }

      window#waybar {
        background: #121212;
        color: #8a8a8a;
        border-bottom: 1px solid #262626;
      }

      #workspaces button {
        padding: 0 7px;
        background: transparent;
        color: #454545;
      }

      #workspaces button.active {
        color: #f0f0f0;
      }

      #workspaces button:hover {
        color: #c8c8c8;
        background: #1c1c1c;
        box-shadow: none;
        text-shadow: none;
      }

      #clock {
        color: #f0f0f0;
        padding: 0 12px;
        letter-spacing: 1px;
      }

      #language,
      #cpu,
      #memory,
      #temperature,
      #pulseaudio,
      #network,
      #battery {
        padding: 0 9px;
        color: #808080;
      }

      #battery.charging {
        color: #f0f0f0;
      }

      #battery.warning {
        color: #c8c8c8;
      }

      #battery.critical,
      #temperature.critical {
        color: #121212;
        background: #e0e0e0;
      }
    '';
  };

  # --- Lock / idle ------------------------------------------------------------
  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
      };

      background = [
        {
          monitor = "";
          path = "screenshot";
          color = "rgba(18, 18, 18, 1.0)";
          blur_passes = 3;
          blur_size = 8;
        }
      ];

      label = [
        {
          monitor = "";
          text = "$TIME";
          font_family = "JetBrainsMono Nerd Font";
          font_size = 64;
          color = "rgba(235, 235, 235, 1.0)";
          position = "0, 120";
          halign = "center";
          valign = "center";
        }
      ];

      input-field = [
        {
          monitor = "";
          size = "220, 44";
          outline_thickness = 2;
          dots_size = 0.2;
          dots_spacing = 0.4;
          outer_color = "rgba(210, 210, 210, 1.0)";
          inner_color = "rgba(18, 18, 18, 0.85)";
          font_color = "rgba(230, 230, 230, 1.0)";
          fade_on_empty = false;
          placeholder_text = "password";
          position = "0, -60";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || ${lib.getExe pkgs.hyprlock}";
        before_sleep_cmd = "loginctl lock-session";
      };

      listener = [
        {
          timeout = 300; # lock after 5 minutes idle
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 480; # then blank the screen
          on-timeout = "hyprctl dispatch dpms off";
          on-resume = "hyprctl dispatch dpms on";
        }
      ];
    };
  };

  # --- Notifications ----------------------------------------------------------
  services.mako = {
    enable = true;
    settings = {
      background-color = "#141414ee";
      text-color = "#d0d0d0";
      border-color = "#2a2a2a";
      border-size = 1;
      border-radius = 6;
      default-timeout = 6000;
      font = "JetBrainsMono Nerd Font 10";
      width = 340;
      anchor = "top-right";
      margin = 8;
      padding = 10;
    };
  };

  # --- Wallpaper --------------------------------------------------------------
  # swaybg, not hyprpaper. hyprpaper 0.8 renders through GBM/EGL and on this
  # VM's QXL GPU it cannot allocate a buffer at 2560x1600 (16.4 MB, at the
  # default 16 MB VGA memory), so it runs but paints nothing:
  #   GBM: Failed to allocate a GBM buffer: bo null
  # swaybg blits through wl_shm in system RAM and needs no GPU buffer.
  # On the compositor's side it is launched from the sessionStart hook.

  # --- Wallpaper: writable copy -----------------------------------------------
  # The wallpaper lives in the read-only store, so it can't be edited in place. Seed a writable
  # copy in ~/Pictures. It is only created when missing, so if you replace the
  # image later a rebuild will never overwrite your version.
  home.activation.seedWallpaper =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      _wall="$HOME/Pictures/Wallpapers/great_wave_of_kanagawa.jpg"
      if [ ! -e "$_wall" ]; then
        $DRY_RUN_CMD install -D -m 0644 ${wallpaper} "$_wall"
      fi
    '';

  # --- Launcher: fuzzel -------------------------------------------------------
  # Wayland-native and tiny; rofi on Wayland means the X11 build or the
  # rofi-wayland fork, which is a lot of surface for an app launcher.
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "JetBrainsMono Nerd Font:size=12";
        prompt = "  ";
        icons-enabled = "yes";
        terminal = "kitty";
        lines = 8;
        width = 42;
        horizontal-pad = 18;
        vertical-pad = 14;
        inner-pad = 8;
      };

      colors = {
        background = "141414ff";
        text = "d0d0d0ff";
        prompt = "808080ff";
        input = "f0f0f0ff";
        match = "ffffffff";
        selection = "2a2a2aff";
        "selection-text" = "ffffffff";
        "selection-match" = "ffffffff";
        border = "262626ff";
      };

      border = {
        width = 1;
        radius = 6;
      };

      dmenu.exit-immediately-if-empty = "yes";
    };
  };

  # --- Packages ---------------------------------------------------------------
  home.packages = with pkgs; [
    kitty
    wl-clipboard
    cliphist
    grim
    slurp
    nerd-fonts.jetbrains-mono # glyphs in the bar
    swaybg # wallpaper (wl_shm; hyprpaper cannot allocate on QXL)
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
