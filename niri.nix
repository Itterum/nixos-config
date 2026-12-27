{
  inputs,
  lib,
  ...
}:
{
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
      "Mod+Shift+Return".action.spawn = "tern-nixos";
      "Mod+Space".action.spawn-sh = "noctalia msg panel-toggle launcher";
      "Mod+Shift+X".action.spawn-sh = "noctalia msg session lock";
      "Mod+Shift+Q".action.close-window = [ ];
      "Mod+Shift+E".action.quit = [ ];
      "Mod+F".action.fullscreen-window = [ ];
      "Mod+Shift+F".action.maximize-column = [ ];
      "Mod+Shift+Space".action.toggle-window-floating = [ ];
      "Mod+R".action.switch-preset-column-width = [ ];
      "Mod+Shift+R".action.switch-preset-window-height = [ ];
      "Mod+Shift+Slash".action.show-hotkey-overlay = [ ];
      "Mod+O".action.toggle-overview = [ ];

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
}
