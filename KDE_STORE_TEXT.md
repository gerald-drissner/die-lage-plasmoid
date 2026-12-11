# Die Lage v2.1.11

## v2.1.11 highlights

- After a restart the widget no longer asks you to download and install the installer ZIP while its local background service is still starting.
- Once the service has answered on a computer, Die Lage remembers it, shows "Starting the background service" and retries on its own every few seconds.
- If the service stays unreachable for three minutes, the widget shows commands to start the existing service again instead of download instructions. First installs from the KDE Store still get the setup screen.
- The public contact address in the package metadata is now admin@drissner.media.

## Files

- KDE Store package: `die-lage-2.1.11.plasmoid`
- Full/helper installer: `die-lage-v2.1.11.zip`
- Stable download alias: `die-lage-latest.zip`

The `.plasmoid` contains the Plasma widget only. The full ZIP additionally installs/updates the local Python helpers and systemd user units.
