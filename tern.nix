{ pkgs, lib, ... }:
let
  runtimeLibraries =
    with pkgs;
    map lib.getLib [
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
    ];

  tern = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "tern-terminal";
    version = "1.0.6";

    src = pkgs.fetchurl {
      url = "https://github.com/stencil-hq/tern/releases/download/v${version}/Tern-${version}-linux-x86_64.tar.gz";
      hash = "sha256-f8yho0RAT8ktccT6MmWPC/2yqGMHGTrukiwvLpYdKvs=";
    };

    sourceRoot = "tern";

    nativeBuildInputs = [
      pkgs.autoPatchelfHook
      pkgs.patchelf
    ];

    buildInputs = runtimeLibraries;
    runtimeDependencies = runtimeLibraries;

    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 tern "$out/bin/tern"
      install -Dm644 LICENSE "$out/share/licenses/tern/LICENSE"
      install -Dm644 THIRD-PARTY-NOTICES.txt "$out/share/doc/tern/THIRD-PARTY-NOTICES.txt"
      runHook postInstall
    '';

    postFixup = ''
      patchelf --add-rpath /run/opengl-driver/lib "$out/bin/tern"
    '';

    meta = {
      description = "Tern terminal workspace";
      homepage = "https://stencil.so/tern";
      license = pkgs.lib.licenses.mit;
      mainProgram = "tern";
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  home.packages = [ tern ];

  home.activation.registerTern = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${tern}/bin/tern register
  '';

  xdg.configFile."systemd/user/tern-remote.service.d/nix.conf".text = ''
    [Service]
    ExecStart=
    ExecStart=${tern}/bin/tern remote serve --user --state-dir %h/.config/tern
  '';
}
