{
  lib,
  stdenv,
  appimageTools,
  writeShellScriptBin,
  dpkg,
  libpng,
  libxkbfile,
  util-linux,

  # Path to the installer, which may not exist. See README.md
  deb,
}:

let
  pname = "cisco-packet-tracer";
  version = "1.0.0";

  # Check file exists so this can fail gracefully
  debPresent = builtins.pathExists deb;



  # The `.deb` only wraps an AppImage, so pull that out first
  appimage = stdenv.mkDerivation {
    pname = "${pname}-appimage";
    inherit version;

    src = deb;

    nativeBuildInputs = [
      dpkg
    ];

    unpackPhase = ''
      echo "Unpacking .deb file"
      mkdir deb
      dpkg-deb -x "$src" deb
      echo "Unpacked .deb file"
    '';

    buildPhase = "true";

    installPhase = ''
      echo "Finding .AppImage file"
      appimage="$(find deb -name '*.AppImage' | head -n1)"
      if [ -z "$appimage" ]; then
        echo "ERROR: No AppImage found in deb"
        ls -R deb || true
        exit 1
      fi
      echo "Found .AppImage file: $appimage"

      mkdir -p $out
      cp "$appimage" "$out/cisco-packet-tracer.AppImage"
    '';
  };



  package = appimageTools.wrapType2 {
    inherit pname version;

    src = "${appimage}/cisco-packet-tracer.AppImage";
    extraPkgs = _: [
      libpng
      libxkbfile
    ];

    extraInstallCommands = ''
      # Add a desktop entry
      mkdir -p "$out/share/applications"
      cat > "$out/share/applications/cisco-packet-tracer.desktop" <<EOF
      [Desktop Entry]
      Type=Application
      Name=Cisco Packet Tracer
      GenericName=Network Simulator
      Comment=Network simulation tool
      Exec=${util-linux}/bin/unshare --user --map-current-user --net $out/bin/cisco-packet-tracer
      Icon=cisco-packet-tracer
      Terminal=false
      Categories=Network;Education;
      EOF
    '';

    meta = {
      description = "Network simulation tool from Cisco";
      homepage = "https://www.netacad.com/courses/packet-tracer";
      platforms = [ "x86_64-linux" ];
      mainProgram = pname;
    };
  };



  # Built instead when the installer is missing
  stub = writeShellScriptBin pname ''
    echo "Cisco Packet Tracer is not installed." >&2
    echo "The build could not find CiscoPacketTracer.deb, so a stub was built instead." >&2
    echo "See packages/cisco-packet-tracer/README.md in nix-modules for how to add the installer." >&2
    exit 1
  '';

in
if debPresent
  then package
  else builtins.warn
    "cisco-packet-tracer: CiscoPacketTracer.deb not found - building a stub package instead. See packages/cisco-packet-tracer/README.md in nix-modules."
    stub
