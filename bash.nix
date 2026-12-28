{ ... }:
{
  programs.bash = {
    enable = true;
    enableCompletion = true;

    historySize = 20000;
    historyFileSize = 50000;
    historyControl = [ "ignoreboth" ];
    historyIgnore = [
      "ls"
      "pwd"
      "exit"
      "clear"
    ];

    shellOptions = [
      "histappend"
      "checkwinsize"
      "globstar"
    ];

    shellAliases = {
      ll = "ls -lah";
      gs = "git status";
      nv = "nvim";
      rebuild = "sudo nixos-rebuild switch --flake ~/dev/nixos-config#nixos";
    };

    initExtra = ''
      mkcd() {
        mkdir -p -- "$1" && cd -- "$1"
      }
    '';
  };
}
