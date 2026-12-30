{ pkgs, ... }:
let
  logger = pkgs.writeScriptBin "gpu-diagnostics" ''
    #!${pkgs.python3}/bin/python3
    ${builtins.readFile ./scripts/gpu-diagnostics.py}
  '';
  collector = mode: {
    Unit.Description = "Crash diagnostics: ${mode} telemetry";
    Service = {
      ExecStart = "${logger}/bin/gpu-diagnostics --mode ${mode}";
      Restart = "on-failure";
      RestartSec = 5;
      RestartPreventExitStatus = [ 75 ];
      UMask = "0077";
      Nice = 10;
      NoNewPrivileges = true;
    };
    Install.WantedBy = [ "default.target" ];
  };
in
{
  home.packages = [ logger ];
  systemd.user.services = {
    gpu-diagnostics-host = collector "host";
    gpu-diagnostics-gpu = collector "gpu";
  };
}
