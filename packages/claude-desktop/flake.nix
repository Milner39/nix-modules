{
  # This is only a temporary solution while waiting for 
  # https://github.com/NixOS/nixpkgs/pull/587988/changes/a62e67e29c63b2770063cc6aca13f598d969b576
  # to get merged into nixpkgs

  inputs = {
    claude-desktop-nix.url = "github:nmcbride/claude-desktop-nix/60e7f9d7f3c29ec5e8f674366cc7e6bb15007794";
  };

  outputs = { claude-desktop-nix, ... }: {
    inherit (claude-desktop-nix) packages;
  };
}
