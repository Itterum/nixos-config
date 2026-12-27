{
  pkgs,
  inputs,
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
in
{
  imports = [
    inputs.noctalia.homeModules.default
    ./niri.nix
    ./helix.nix
    ./noctalia.nix
    ./tern.nix
    ./foot.nix
    ./git.nix
    ./bash.nix
    ./cli.nix
    ./browsers.nix
  ];

  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    inputs.prism-launcher.packages.${pkgs.stdenv.hostPlatform.system}.default
    nautilus
    keepassxc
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
    "$HOME/.local/bin"
  ];

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };
}
