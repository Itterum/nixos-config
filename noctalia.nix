{
  config,
  inputs,
  pkgs,
  ...
}:
let
  neovimTemplateSource = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/noctalia-dev/community-templates/849e65f052a42c36f8939fe9bf58e4e45f1bfca1/neovim/matugen-template.lua";
    hash = "sha256-TMJupd13ngBVxPqXCtfWiKaaHgXo+ZOB11/EKh4RWyE=";
  };
  # Notify statusline and other plugins after Base16 applies the palette.
  neovimTemplate = pkgs.runCommand "noctalia-neovim-template.lua" { } ''
    substitute ${neovimTemplateSource} "$out" \
      --replace-fail $'end\n\n-- Register a signal handler' \
      $'  vim.api.nvim_exec_autocmds("ColorScheme", { pattern = "noctalia" })\nend\n\n-- Register a signal handler'
  '';
in
{
  programs.noctalia = {
    enable = true;
    extraPackages = with pkgs; [
      gpu-screen-recorder
      slurp
    ];

    settings = {
      plugins = {
        enabled = [
          "noctalia/umbriel-companion"
          "noctalia/screen_recorder"
        ];
        source = [
          {
            name = "official";
            kind = "path";
            location = "${inputs.noctalia-plugins}";
            enabled = true;
          }
          {
            name = "community";
            kind = "git";
            location = "https://github.com/noctalia-dev/community-plugins";
            enabled = true;
          }
        ];
      };
      bar.default = {
        start = [
          "workspaces"
          "noctalia/umbriel-companion:bar"
        ];
        center = [ ];
        end = [
          "media"
          "noctalia/screen_recorder:recorder"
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
            "foot"
            "gtk3"
            "gtk4"
            "helix"
            "niri"
            "umbriel"
            "luciole"
          ];
          community_ids = [ "tern" ];
          user.nvim-base16 = {
            input_path = "${neovimTemplate}";
            output_path = "$XDG_CONFIG_HOME/nvim/lua/matugen.lua";
            post_hook = ''${pkgs.procps}/bin/pkill --signal USR1 --require-handler --euid ${config.home.username} --exact nvim || test "$?" -eq 1'';
          };
        };
      };

      wallpaper = {
        enabled = true;
        default.path = "${./wallpaper2.png}";
      };

      widget = {
        clock.format = "{:%H:%M:%S}";
        workspaces.style = "minimal";
      };
    };
  };
}
