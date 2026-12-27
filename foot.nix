{ config, ... }:
{
  programs.foot = {
    enable = true;

    settings = {
      main = {
        include = "${config.xdg.configHome}/foot/themes/noctalia";
        font = "monospace:size=10";
        pad = "6x6";
      };

      scrollback.lines = 10000;
    };
  };
}
