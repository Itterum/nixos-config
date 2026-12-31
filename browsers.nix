{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    (firefox.override {
      extraPolicies.Preferences."widget.use-xdg-desktop-portal.file-picker" = {
        Value = 1;
        Status = "locked";
      };
    })
    google-chrome
    brave
  ];
}
