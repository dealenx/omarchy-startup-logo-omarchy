# Omarchy Startup Logo

The Omarchy wordmark — the same vector the boot splash draws — as a bar widget.
Left click opens the Omarchy menu (the one on `Super + Space`), right click opens
a terminal.

![preview](preview.png)

## Install

```bash
omarchy plugin add https://github.com/dealenx/omarchy-startup-logo-omarchy --enable
omarchy bar put dealenx.logo --section left --index 0
```

The plugin ships as `dealenx.logo`; `omarchy plugin add` puts it in
`~/.config/omarchy/plugins/dealenx.logo/`.

## Use

| Action | Result |
|--------|--------|
| Left click | Opens the Omarchy menu |
| Right click | Opens a terminal (`xdg-terminal-exec`) |
| Hover | The wordmark brightens from 85% to full |
| Press | The wordmark shrinks 4% and dims, then settles back |

## Why a widget and not `omarchy.menu`

`omarchy.menu` draws a single icon glyph from the `omarchy` font. That font has
no Latin letters — only icons — so the full wordmark comes from the vector path
`$OMARCHY_PATH/default/splash/ui/Logo.qml` uses, drawn with `QtQuick.Shapes`.

Do not clone `omarchy.menu` to change its icon: a clone takes over
`resolveEnabledId("omarchy.menu")`, and the shell then routes the menu's IPC to
the clone, whose `Menu.qml` never opens.

## Size

The wordmark is a 15-unit pixel grid (1215×285). The widget draws it at
`barSize / 2` tall — 19 px on a 38 px bar — which is exactly one screen pixel
per grid pixel, so it stays crisp. It needs `[bar] size-horizontal = 38` (or an
even `barSize`) for that to hold.

## Translations

Strings live in `i18n/`, one flat JSON catalog per language. `en.json` is the
fallback; add `<code>.json` for any of Omarchy's languages.

## License

MIT
