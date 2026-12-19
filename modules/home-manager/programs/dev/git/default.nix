{
  configRoot,
  moduleConfig,
  lib,
  pkgs,
  pkgs-unstable,
  ...
} @ args:

let
  # Get module configuration
  cfg = moduleConfig;

  pkg = pkgs.git;
in
{
  # === Options ===
  options = {
    "enable" = lib.mkOption {
      description = "Whether to enable `git`.";
      default = false;
      type = lib.types.bool;
    };

    "user"."name" = lib.mkOption {
      description = "Name to attach to commits.";
      default = "anon";
      type = lib.types.str;
    };

    "user"."email" = lib.mkOption {
      description = "Email to attach to commits.";
      default = "<>";
      type = lib.types.str;
    };
  };
  # === Options ===


  # === Config ===
  config = lib.mkIf cfg.enable {
    programs.git = {
      enable = true;
      package = pkg;

      settings = {
        user = {
          name = cfg.user.name;
          email = cfg.user.email;
        };

        init.defaultBranch = "main";
        safe.directory = [ "/etc/nixos" ];
      };
    };
  };
  # === Config ===
}
