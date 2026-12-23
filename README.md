# noctalia-plugins

My plugins for the [Noctalia](https://noctalia.dev) shell.

| Plugin | What it does |
|---|---|
| `app-workspaces` | Bar button with a popup that toggles the Spotify, Discord, Steam and Mail special workspaces in Hyprland |
| `spotify-overlay` | Floating now-playing overlay for Spotify with cover art, controls and a seek bar. Needs `playerctl`. |

## Install

```sh
noctalia msg plugins source add digitalily git https://github.com/tasogare-digitalily/noctalia-plugins
noctalia msg plugins enable digitalily/app-workspaces
```

Then add a widget of type `digitalily/app-workspaces:trigger` to the bar.

For the Spotify overlay, enable it and bind the toggle to a key:

```sh
noctalia msg plugins enable digitalily/spotify-overlay
noctalia msg panel-toggle digitalily/spotify-overlay:overlay
```

## Update

```sh
noctalia msg plugins update digitalily
```

When changing a plugin, bump `version` in both its `plugin.toml` and `catalog.toml`.
