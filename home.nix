{
  pkgs,
  inputs,
  lib,
  ...
}:
let
  androidBuildToolsVersion = "35.0.0";
  androidSdk =
    (pkgs.androidenv.composeAndroidPackages {
      platformVersions = [ "36" ];
      buildToolsVersions = [ androidBuildToolsVersion ];
      toolsVersion = null;
      includeCmake = false;
    }).androidsdk;
  androidHome = "${androidSdk}/libexec/android-sdk";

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
    jdk17
    androidSdk
    (android-studio.withSdk androidSdk)
  ];

  home.sessionVariables = {
    JAVA_HOME = pkgs.jdk17.home;
    ANDROID_HOME = androidHome;
    GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidHome}/build-tools/${androidBuildToolsVersion}/aapt2";
  };

  home.sessionPath = [
    "${androidHome}/platform-tools"
  ];

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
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

  programs.niri.config = lib.mkOptionDefault (
    lib.mkAfter [
      (inputs.niri-flake.lib.kdl.leaf "include" [
        "~/.config/niri/noctalia.kdl"
        { optional = true; }
      ])
    ]
  );

  programs.niri.settings = {
    outputs."HDMI-A-1" = {
      mode = {
        width = 1920;
        height = 1080;
        refresh = 74.973;
      };
      scale = 1.0;
    };

    input.keyboard.xkb = {
      layout = "us,ru";
      options = "grp:shifts_toggle,caps:ctrl_modifier";
    };

    cursor = {
      theme = "Bibata-Modern-Classic";
      size = 24;
    };

    prefer-no-csd = true;
    hotkey-overlay.skip-at-startup = true;

    layout = {
      gaps = 0;
      background-color = "transparent";
      focus-ring.enable = false;
      border = {
        enable = true;
        width = 2;
      };
    };

    layer-rules = [
      {
        matches = [ { namespace = "^noctalia-wallpaper$"; } ];
        place-within-backdrop = true;
      }
    ];

    binds = {
      "Mod+Return".action.spawn = "foot";
      "Mod+Shift+Return".action.spawn = "${ternLauncher}/bin/tern-nixos";
      "Mod+D".action.spawn-sh = "noctalia msg panel-toggle launcher";
      "Mod+Shift+X".action.spawn-sh = "noctalia msg session lock";
      "Mod+Shift+Q".action.close-window = [ ];
      "Mod+Shift+E".action.quit = [ ];
      "Mod+F".action.fullscreen-window = [ ];
      "Mod+Shift+F".action.maximize-column = [ ];
      "Mod+Shift+Space".action.toggle-window-floating = [ ];
      "Mod+R".action.switch-preset-column-width = [ ];
      "Mod+Shift+R".action.switch-preset-window-height = [ ];
      "Mod+Shift+Slash".action.show-hotkey-overlay = [ ];

      "Mod+H".action.focus-column-left = [ ];
      "Mod+L".action.focus-column-right = [ ];
      "Mod+J".action.focus-window-or-workspace-down = [ ];
      "Mod+K".action.focus-window-or-workspace-up = [ ];
      "Mod+Shift+H".action.move-column-left = [ ];
      "Mod+Shift+L".action.move-column-right = [ ];
      "Mod+Shift+J".action.move-window-down = [ ];
      "Mod+Shift+K".action.move-window-up = [ ];

      "Mod+Page_Up".action.focus-workspace-up = [ ];
      "Mod+Page_Down".action.focus-workspace-down = [ ];
      "Mod+Shift+Page_Up".action.move-window-to-workspace-up = [ ];
      "Mod+Shift+Page_Down".action.move-window-to-workspace-down = [ ];

      "Mod+1".action.focus-workspace = 1;
      "Mod+2".action.focus-workspace = 2;
      "Mod+3".action.focus-workspace = 3;
      "Mod+4".action.focus-workspace = 4;
      "Mod+5".action.focus-workspace = 5;
      "Mod+6".action.focus-workspace = 6;
      "Mod+7".action.focus-workspace = 7;
      "Mod+8".action.focus-workspace = 8;
      "Mod+9".action.focus-workspace = 9;
      "Mod+0".action.focus-workspace = 10;

      "XF86AudioRaiseVolume" = {
        allow-when-locked = true;
        action.spawn-sh = "noctalia msg volume-up";
      };
      "XF86AudioLowerVolume" = {
        allow-when-locked = true;
        action.spawn-sh = "noctalia msg volume-down";
      };
      "XF86AudioMute" = {
        allow-when-locked = true;
        action.spawn-sh = "noctalia msg volume-mute";
      };
      "XF86AudioMicMute" = {
        allow-when-locked = true;
        action.spawn-sh = "noctalia msg mic-mute";
      };
    };

    spawn-at-startup = [
      { command = [ "noctalia" ]; }
    ];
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
        source = "wallpaper";
        wallpaper_scheme = "m3-tonal-spot";
        mode = "dark";
        shell_mode = "follow";
        pure_black_dark = true;
        sync_color_scheme = true;
        terminal_colors = "palette";
        templates = {
          builtin_ids = [
            "emacs"
            "foot"
            "gtk3"
            "gtk4"
            "helix"
            "niri"
          ];
          community_ids = [ "tern" ];
        };
      };

      wallpaper = {
        enable = true;
        default.path = "${./wallpaper2.png}";
      };

      widget = {
        clock.format = "{:%H:%M:%S}";
        workspaces.style = "minimal";
      };
    };
  };
}
