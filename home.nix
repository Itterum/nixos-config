{
  pkgs,
  inputs,
  lib,
  ...
}:
let
  ternLauncher = pkgs.writeShellScriptBin "tern-nixos" ''
    export LD_LIBRARY_PATH="${
      pkgs.lib.makeLibraryPath (
        with pkgs;
        [
          stdenv.cc.cc.lib
          wayland
          libxkbcommon
          libxcb
          libx11
          libxcursor
          libxi
          libxrandr
          libglvnd
          vulkan-loader
          fontconfig
          freetype
          glib
          gtk3
          webkitgtk_4_1
          dbus
        ]
      )
    }:/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

    exec "$HOME/.local/share/tern/build/tern" "$@"
  '';
in
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  home.stateVersion = "26.11";

  # home.packages = with pkgs; [

  # ];

  home.packages = with pkgs; [
    inputs.prism-launcher.packages.${pkgs.system}.default
    yazi
    nautilus
    ternLauncher
    keepassxc
    emacs
    bibata-cursors
  ];

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
    sway.enable = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "lyashenko.ivan";
        email = "ivan.lyashenko.it@gmail.com";
      };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
  };

  programs.helix = {
    enable = true;
    extraPackages = with pkgs; [
      nil
      nixfmt-rfc-style
    ];
    settings = {
      theme = "noctalia";
    };
    languages = {
      language-server.nil.command = "nil";
      language = [
        {
          name = "nix";
          language-servers = [ "nil" ];
          formatter.command = "nixfmt";
          auto-format = true;
        }
      ];
    };
  };

  wayland.windowManager.sway = {
    enable = true;
    extraConfig = ''
      include ~/.config/sway/noctalia
    '';
    config = {
      output."HDMI-A-1" = {
        mode = "1920x1080@74.973Hz";
        scale = "1";
      };
      modifier = "Mod4";
      bars = [ ];
      startup = [
        { command = "noctalia"; }
      ];
      window = {
        border = 2;
        titlebar = false;
      };
      floating.border = 2;
      gaps.inner = 0;

      keybindings = lib.mkOptionDefault {
        "Mod4+d" = "exec noctalia msg panel-toggle launcher";
        "Mod4+Shift+x" = "exec noctalia msg session lock";
        "Mod4+Shift+Return" = "exec ${ternLauncher}/bin/tern-nixos";
      };
      input."type:keyboard" = {
        xkb_layout = "us,ru";
        xkb_options = "grp:shifts_toggle,caps:ctrl_modifier";
      };
    };
  };

  programs.noctalia = {
    enable = true;

    settings = {
      bar.default = {
        start = [
          "workspaces"
        ];
        center = [ ];
        end = [
          "media"
          "tray"
          "caffeine"
          "notifications"
          "clipboard"
          "keyboard_layout"
          "bluetooth"
          "volume"
          "brightness"
          "clock"
          "control-center"
        ];
        margin_ends = 0;
        radius = 0;
      };

      control_center = {
        sidebar = "none";
        sidebar_section = "none";
        width = 600;
        shortcuts = [
          "bluetooth"
          "caffeine"
          "notification"
          "power_profile"
          "system"
        ];
      };

      lockscreen_widgets = {
        enabled = false;
        schema_version = 2;
        widget_order = [ "lockscreen-login-box@HDMI-A-1" ];

        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };

        widget."lockscreen-login-box@HDMI-A-1" = {
          box_height = 196.0;
          box_width = 810.0;
          cx = 960.0;
          cy = 898.0;
          output = "HDMI-A-1";
          placement_height = 1080.0;
          placement_width = 1920.0;
          rotation = 0.0;
          type = "login_box";

          settings = {
            background_color = "surface_container";
            background_opacity = 0.88;
            background_radius = 0.0;
            center_password_text = false;
            input_opacity = 1.0;
            input_radius = 0.0;
            layout = "regular";
            show_caps_lock = true;
            show_keyboard_layout = true;
            show_login_button = true;
            show_media = true;
            show_media_controls = true;
            show_password_reveal = true;
            show_session_buttons = true;
            show_unlock_hint = true;
            show_weather = true;
          };
        };
      };

      osd.position = "top_right";

      shell.launcher = {
        categories = false;
        compact = true;
        layout = "simple";
        show_icons = false;
      };

      shell.panel = {
        control_center_placement = "floating";
        control_center_position = "auto";
        open_near_click_control_center = true;
      };

      theme = {
        builtin = "Ayu";
        source = "builtin";
        wallpaper_scheme = "m3-content";
        templates = {
          builtin_ids = [
            "emacs"
            "foot"
            "gtk3"
            "gtk4"
            "helix"
            "sway"
          ];
          community_ids = [ "tern" ];
        };
      };

      wallpaper = {
        enable = true;
        default.path = "${./wallpaper.jpg}";
      };

      widget = {
        clock.format = "{:%H:%M:%S}";
        workspaces.style = "minimal";
      };
    };
  };
}
