Download the latest Ubuntu installer from https://www.netacad.com/resources/lab-downloads.

Move the installer to this directory and name it `CiscoPacketTracer.deb`

Run
```
git add --intent-to-add ./CiscoPacketTracer.deb
git update-index --assume-unchanged ./CiscoPacketTracer.deb
```
To trick nix into still adding the installer to the nix store

Enable it with `modules.programs.networking.cisco-packet-tracer.enable`.

Never commit the installer: it can't be redistributed, and this repository is
public. It is only found when this repository is used from a local checkout;
fetched from GitHub, a stub is built instead.
