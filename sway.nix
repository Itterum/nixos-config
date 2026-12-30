{ lib, osConfig, ... }:
let
  modifier = "Mod4";
in
{
  home.pointerCursor.sway.enable = true;

  wayland.windowManager.sway = {
    enable = true;
    package = osConfig.programs.sway.package;
    checkConfig = true;
    systemd.dbusImplementation = osConfig.services.dbus.implementation;
    extraConfig = ''
      include ~/.config/sway/noctalia*
    '';

    config = {
      defaultWorkspace = "workspace number 1";
      inherit modifier;
      terminal = "foot";
      menu = "noctalia msg panel-toggle launcher";
      bindkeysToCode = true;

      output."HDMI-A-1" = {
        mode = "1920x1080@74.973Hz";
        scale = "1";
      };
      input."type:keyboard" = {
        xkb_layout = "us,ru";
        xkb_options = "grp:shifts_toggle";
      };

      bars = [ ];
      startup = [ { command = "noctalia"; } ];
      window = {
        border = 2;
        titlebar = false;
      };
      floating.border = 2;
      gaps.inner = 0;

      keybindings = lib.mkOptionDefault {
        "${modifier}+Shift+Return" = "exec tern";
        "${modifier}+Shift+x" = "exec noctalia msg session lock";
        "${modifier}+Shift+a" = "exec luciole";
        "Print" = "exec noctalia msg screenshot-region";

        "--locked XF86AudioRaiseVolume" = "exec noctalia msg volume-up";
        "--locked XF86AudioLowerVolume" = "exec noctalia msg volume-down";
        "--locked --no-repeat XF86AudioMute" = "exec noctalia msg volume-mute";
        "--locked --no-repeat XF86AudioPlay" = "exec noctalia msg media toggle";
        "--locked XF86AudioNext" = "exec noctalia msg media next";
        "--locked XF86AudioPrev" = "exec noctalia msg media previous";
      };
    };
  };
}
