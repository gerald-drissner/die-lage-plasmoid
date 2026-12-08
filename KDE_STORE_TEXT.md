# Die Lage v2.1.10

## v2.1.10 highlights

- Maintenance release after a full code audit; no new features, no changed settings.
- Updating or uninstalling without `--purge` keeps the helper's data cache (`~/.cache/die-lage`) as documented. Earlier installers deleted it on every update.
- The full installer ZIP now unpacks into a `die-lage-latest` folder, as the README and the widget's setup instructions say.
- With Open-Meteo as weather source the widget no longer loads the OpenWeather logo from the internet.
- The AppStream screenshot link works again.

## Files

- KDE Store package: `die-lage-2.1.10.plasmoid`
- Full/helper installer: `die-lage-v2.1.10.zip`
- Stable download alias: `die-lage-latest.zip`

The `.plasmoid` contains the Plasma widget only. The full ZIP additionally installs/updates the local Python helpers and systemd user units.
