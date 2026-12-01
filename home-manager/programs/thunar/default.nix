{
  config,
  lib,
  ...
}:
let
  cfg = config.cave.programs.thunar;
in
{
  options.cave = {
    programs.thunar.enable = lib.mkEnableOption "enable programs.thunar config";
  };

  config = lib.mkIf cfg.enable {
    xdg = {
      configFile = {
        Thunar = {
          source = ./config;
          recursive = true;
        };
      };
    };
  };
}
