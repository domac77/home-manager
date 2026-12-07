{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    mkIf
    mkOption
    types
    optionalString
    ;

  cfg = config.services.swayosd;
  tomlFormat = pkgs.formats.toml { };

in
{
  meta.maintainers = [ lib.hm.maintainers.pltanton ];

  imports = [
    (lib.mkRemovedOptionModule [
      "services"
      "swayosd"
      "display"
    ] "The --display flag is no longer available in swayosd-server.")
  ];

  options.services.swayosd = {
    enable = lib.mkEnableOption ''
      swayosd, a GTK based on screen display for keyboard shortcuts like
      caps-lock and volume'';

    package = lib.mkPackageOption pkgs "swayosd" { };

    topMargin = mkOption {
      type = types.nullOr (
        types.addCheck types.float (f: f >= 0.0 && f <= 1.0)
        // {
          description = "float between 0.0 and 1.0 (inclusive)";
        }
      );
      default = null;
      example = 1.0;
      description = "OSD margin from top edge (0.5 would be screen center).";
    };

    settings = mkOption {
      inherit (tomlFormat) type;
      default = { };
      example = {
        server = {
          style = "/etc/xdg/swayosd/style.css";
          top_margin = 0.85;
          max_volume = 150;
          min_brightness = 5;
          show_percentage = true;
          playerctl_format = "{artist} - {title}";
          keyboard_backlight = true;
          duration = 1000;
        };

        client = { };
      };
      description = ''
        Configuration written to
        {file}`$XDG_CONFIG_HOME/swayosd/config.toml`
      '';
    };

    stylePath = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/etc/xdg/swayosd/style.css";
      description = ''
        Use a custom Stylesheet file instead of looking for one.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      (lib.hm.assertions.assertPlatform "services.swayosd" pkgs lib.platforms.linux)
    ];

    home.packages = [ cfg.package ];

    xdg.configFile = {
      "swayosd/config.toml" = mkIf (cfg.settings != { }) {
        source = tomlFormat.generate "config.toml" cfg.settings;
      };
    };

    systemd.user = {
      services.swayosd = {
        Unit = {
          Description = "Volume/backlight OSD indicator";
          PartOf = [ config.wayland.systemd.target ];
          After = [ config.wayland.systemd.target ];
          ConditionEnvironment = "WAYLAND_DISPLAY";
          Documentation = "man:swayosd(1)";
          StartLimitBurst = 5;
          StartLimitIntervalSec = 10;
        };

        Service = {
          Type = "simple";
          ExecStart =
            "${cfg.package}/bin/swayosd-server"
            + (optionalString (cfg.stylePath != null) " --style ${lib.escapeShellArg cfg.stylePath}")
            + (optionalString (cfg.topMargin != null) " --top-margin ${toString cfg.topMargin}");
          Restart = "always";
          RestartSec = "2s";
        };

        Install = {
          WantedBy = [ config.wayland.systemd.target ];
        };
      };
    };
  };
}
