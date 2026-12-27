{
  ...
}:
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "lyashenko.ivan";
        email = "ivan.lyashenko.it@gmail.com";
      };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
  };
}
