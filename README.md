# noctalia-plugins

My plugins for the [Noctalia](https://noctalia.dev) shell.

| Plugin | What it does |
|---|---|
| `app-workspaces` | Bar button with a popup that toggles the Spotify, Discord, Steam and Mail special workspaces in Hyprland, or scratchpads of the same names in Umbriel |
| `spotify-overlay` | Floating now-playing overlay for Spotify with cover art, controls and a seek bar. Needs `playerctl`. |
| `notes` | Fork of the official `noctalia/notes` with a lock button that keeps the panel open when you click elsewhere |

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

For the lockable notes, enable it in place of the official plugin (both use the `/nt` launcher prefix and the same notes folder):

```sh
noctalia msg plugins enable digitalily/notes
noctalia msg config-set widget.notes.type '"digitalily/notes:notes"'
noctalia msg plugins disable noctalia/notes
```

## Update

```sh
noctalia msg plugins update digitalily
```

When changing a plugin, bump `version` in both its `plugin.toml` and `catalog.toml`.
