{
  configRoot,
  moduleConfig,
  lib,
  pkgs,
  pkgs-unstable,
  pkgs-local,
  ...
} @ args:

let
  # Get module configuration
  cfg = moduleConfig;
in
{
  # === Options ===
  options = {
    "enable" = lib.mkOption {
      description = "Whether to enable `cisco-packet-tracer`.";
      default = false;
      type = lib.types.bool;
    };
  };
  # === Options ===


  # === Config ===
  config = lib.mkIf cfg.enable {
    # A stub is built if the installer is missing
    home.packages = [
      pkgs-local.cisco-packet-tracer
    ];
  };
  # === Config ===
}
