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


  /*
    32-bit support only exists on x86_64. `hardware.graphics.enable32Bit`
    fails an assertion on any other platform, so every 32-bit setting is gated
    on this to keep the profile usable on, for example, aarch64.
  */
  has32Bit = pkgs.stdenv.hostPlatform.isx86_64;
in
{
  # === Options ===
  options = {
    "enable" = lib.mkOption {
      description = ''
        Whether to enable the `gaming` profile.

        Sets the system-level options that games and launchers need: graphics
        drivers (including 32-bit), 32-bit audio, controller support and
        running unpatched binaries.

        Covers everything `programs.steam.enable` does apart from installing
        Steam, so Steam can be installed through home-manager instead.

        Not included here:
        - Installing launchers.
        - Firewall ports for Steam Remote Play, Local Network Game Transfers
          or dedicated servers.
        - A Gamescope session.
      '';
      default = false;
      type = lib.types.bool;
    };
  };
  # === Options ===


  # === Config ===
  config = lib.mkIf cfg.enable {

    # === NixOS Tools ===

    /*
      Lets unpatched, dynamically linked binaries run, such as native Linux
      games from GOG or itch.io, and modding tools.
    */
    programs.nix-ld = {
      enable = lib.mkDefault true;
      package = lib.mkDefault pkgs.nix-ld;
    };

    # === NixOS Tools ===


    # === Hardware ===

    /*
      Exposes the graphics drivers in `/run/opengl-driver` and, with
      `enable32Bit`, `/run/opengl-driver-32`. Steam's FHS environment loads
      drivers from these paths, and many games, including 32-bit Windows games
      run through Wine or Proton, still need the 32-bit ones.
    */
    hardware.graphics = {
      enable = lib.mkDefault true;
      enable32Bit = lib.mkIf has32Bit (lib.mkDefault true);
    };

    /*
      udev rules for Valve hardware (Steam Controller, Index, Vive) and other
      supported controllers, and loads the `uinput` kernel module that Steam
      Input needs.
    */
    hardware.steam-hardware.enable = lib.mkDefault true;

    # === Hardware ===


    # === Services ===

    /*
      32-bit ALSA support for whichever sound server the host uses. Set only
      when that server is enabled, as `programs.steam` does, so this profile
      never enables one itself.
    */
    services.pipewire.alsa.support32Bit = lib.mkIf
      (has32Bit && configRoot.services.pipewire.alsa.enable)
      (lib.mkDefault true);

    services.pulseaudio.support32Bit = lib.mkIf
      (has32Bit && configRoot.services.pulseaudio.enable)
      (lib.mkDefault true);

    # === Services ===

  };
  # === Config ===
}
