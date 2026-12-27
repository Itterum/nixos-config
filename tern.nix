{ pkgs, ... }:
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
  home.packages = [ ternLauncher ];
}
