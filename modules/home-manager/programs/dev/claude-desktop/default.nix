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
      description = "Whether to enable `claude-desktop`.";
      default = false;
      type = lib.types.bool;
    };
  };
  # === Options ===


  # === Config ===
  config = lib.mkIf cfg.enable {
    # Cowork needs system-level setup
    home.packages = [
      pkgs-local.claude-desktop
    ];
  };
  # === Config ===
}
