{ pkgs, lib, ... }:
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
  home.packages = with pkgs; [
    jdk17
    androidSdk
    (android-studio.withSdk androidSdk)
  ];

  home.sessionVariables = {
    JAVA_HOME = pkgs.jdk17.home;
    ANDROID_HOME = androidHome;
    GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidHome}/build-tools/${androidBuildToolsVersion}/aapt2";
  };

  home.sessionPath = lib.mkBefore [
    "${androidHome}/platform-tools"
  ];
}
