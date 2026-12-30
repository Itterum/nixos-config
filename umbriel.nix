{ inputs, ... }:
let
  once = action: {
    inherit action;
    repeat = false;
  };
in
{
  imports = [ inputs.umbriel.homeModules.default ];

  programs.umbriel = {
    enable = true;
    settings = {
      general = {
        autostart = [ "noctalia" ];
        show_cheatsheet = false;
      };

      include.optional.files = [ "~/.config/umbriel/noctalia.toml" ];

      output."HDMI-A-1" = {
        mode = "1920x1080@74.973";
        scale = 1.0;
        workspaces = 10;
        direct_scanout = false;
      };

      input = {
        keyboard = {
          layout = "us,ru";
          options = "grp:shifts_toggle";
        };
        cursor = {
          theme = "Bibata-Modern-Classic";
          size = 24;
        };
      };

      layout = {
        mode = "scrolling";
        gap = 0;
        extent_presets = [
          0.333
          0.5
          0.667
          1.0
        ];
        scrolling.default_extent_fraction = 0.5;
      };

      keybinds = {
        "Mod+Return" = once "spawn foot";
        "Mod+Shift+Return" = once "spawn tern";
        "Mod+Space" = once "spawn noctalia msg panel-toggle launcher";
        "Mod+E" = once "spawn luciole";
        "Mod+Shift+X" = once "spawn noctalia msg session lock";
        "Mod+Shift+Q" = once "window-close";
        "Mod+Shift+E" = once "session-quit";
        "Mod+F" = once "window-toggle-fullscreen";
        "Mod+Shift+F" = once "window-toggle-maximize";
        "Mod+Shift+Space" = once "window-toggle-floating";
        "Mod+R" = "window-cycle-primary-extent";
        "Mod+O" = once "overview-toggle";
        "Mod+W" = once "column-toggle-tabbed";

        "Mod+H" = "window-focus-left";
        "Mod+L" = "window-focus-right";
        "Mod+J" = "window-focus-or-workspace-down";
        "Mod+K" = "window-focus-or-workspace-up";
        "Mod+Shift+H" = "column-move-left";
        "Mod+Shift+L" = "column-move-right";
        "Mod+Shift+J" = "window-move-down";
        "Mod+Shift+K" = "window-move-up";

        "Mod+Page_Up" = "workspace-previous";
        "Mod+Page_Down" = "workspace-next";
        "Mod+Shift+Page_Up" = "window-move-to-workspace-previous";
        "Mod+Shift+Page_Down" = "window-move-to-workspace-next";

        "Mod+1" = "workspace-switch --index 1";
        "Mod+2" = "workspace-switch --index 2";
        "Mod+3" = "workspace-switch --index 3";
        "Mod+4" = "workspace-switch --index 4";
        "Mod+5" = "workspace-switch --index 5";
        "Mod+6" = "workspace-switch --index 6";
        "Mod+7" = "workspace-switch --index 7";
        "Mod+8" = "workspace-switch --index 8";
        "Mod+9" = "workspace-switch --index 9";
        "Mod+0" = "workspace-switch --index 10";
        "Mod+Shift+1" = "window-move-to-workspace --index 1";
        "Mod+Shift+2" = "window-move-to-workspace --index 2";
        "Mod+Shift+3" = "window-move-to-workspace --index 3";
        "Mod+Shift+4" = "window-move-to-workspace --index 4";
        "Mod+Shift+5" = "window-move-to-workspace --index 5";
        "Mod+Shift+6" = "window-move-to-workspace --index 6";
        "Mod+Shift+7" = "window-move-to-workspace --index 7";
        "Mod+Shift+8" = "window-move-to-workspace --index 8";
        "Mod+Shift+9" = "window-move-to-workspace --index 9";
        "Mod+Shift+0" = "window-move-to-workspace --index 10";

        "Alt+Tab" = "window-switcher-hold";
        "Alt+Shift+Tab" = "window-switcher-hold reverse";
        "Print" = once "screenshot-region";

        "XF86AudioRaiseVolume" = {
          action = "spawn noctalia msg volume-up";
          allow_when_locked = true;
        };
        "XF86AudioLowerVolume" = {
          action = "spawn noctalia msg volume-down";
          allow_when_locked = true;
        };
        "XF86AudioMute" = (once "spawn noctalia msg volume-mute") // {
          allow_when_locked = true;
        };
        "XF86AudioPlay" = (once "spawn noctalia msg media toggle") // {
          allow_when_locked = true;
        };
        "XF86AudioNext" = {
          action = "spawn noctalia msg media next";
          allow_when_locked = true;
        };
        "XF86AudioPrev" = {
          action = "spawn noctalia msg media previous";
          allow_when_locked = true;
        };
      };
    };
  };
}
