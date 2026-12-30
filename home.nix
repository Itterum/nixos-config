{
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.noctalia.homeModules.default
    ./niri.nix
    ./sway.nix
    ./umbriel.nix
    ./luciole.nix
    ./helix.nix
    ./nixvim.nix
    ./noctalia.nix
    ./tern.nix
    ./foot.nix
    ./git.nix
    ./bash.nix
    ./cli.nix
    ./gpu-diagnostics.nix
    ./browsers.nix
    ./android.nix
  ];

  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    inputs.prism-launcher.packages.${pkgs.stdenv.hostPlatform.system}.default
    nautilus
    keepassxc
    bibata-cursors
    gearlever
  ];

  home.sessionPath = [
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
