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
    # Requires
    # `programs.nix-ld = true;`
    # Cowork needs additional system-level setup
    home.packages = [
      pkgs-local.claude-desktop
    ];
  };
  # === Config ===
}
