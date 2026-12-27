{ pkgs, ... }:
{
  home.packages = with pkgs; [
    yazi
    ripgrep
    fd
    bat
    jq
    btop
    ncdu
    nix-output-monitor
    nvd
    lazydocker
    uv
  ];

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    nix-direnv.enable = true;
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;

    defaultCommand = "fd --type f --hidden --exclude .git";
    fileWidget.command = "fd --type f --hidden --exclude .git";
    changeDirWidget.command = "fd --type d --hidden --exclude .git";

    defaultOptions = [
      "--height=40%"
      "--layout=reverse"
      "--border"
      "--color=base16"
    ];

    fileWidget.options = [
      "--preview 'bat --color=always --style=numbers --line-range=:150 {}'"
    ];
  };

  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
  };
}
