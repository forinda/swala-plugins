# Rosé Pine

Rosé Pine: Dawn for light, the main theme or Moon for dark.

## Picking one

In the settings window (Ctrl+Comma, Theme), or in `~/.config/swala/config.json`:

```jsonc
"theme": "rose-pine-theme:main"               // Rosé Pine
"theme": "rose-pine-theme:moon"               // Rosé Pine Moon
```

Each follows the desktop's light or dark color scheme; `{ "light": ..., "dark": ... }` picks one of each.

| Theme | Light | Dark |
|---|---|---|
| `rose-pine-theme:main` | Rosé Pine Dawn | Rosé Pine |
| `rose-pine-theme:moon` | Rosé Pine Dawn | Rosé Pine Moon |

## Where the colors come from

Rosé Pine for VS Code (rose-pine/vscode), Open VSX mvllow.rose-pine 2.15.2.

Each theme file was made from the upstream VS Code theme: the window's colors from its workbench colors,
code colors from its token colors by TextMate scope (the most specific selector, as VS Code picks them),
semantic token colors where the scopes say nothing more specific.

## Changed for contrast

swala checks every theme against zui's contrast pairs (WCAG 2.2: 4.5:1 for text and code, 3:1 for borders,
scrollbars, the caret and warnings). Where the upstream color falls short it was mixed toward white (dark
variants) or black (light ones) just far enough, keeping its hue; a selection or hover too strong for the
text on it was eased toward the background instead.

- **Rosé Pine Dawn**
  - ui.text_muted: #797593 raised to #6e6a85 (3.85:1 to 4.52:1)
  - ui.invalid: #b4637a raised to #a35a6f (3.84:1 to 4.52:1)
  - ui.warning: #ea9d34 raised to #be802a (2.05:1 to 3.02:1)
  - ui.caret: #9893a5 raised to #8b8697 (2.56:1 to 3.02:1)
  - ui.border: #faf4ed raised to #8f8b87 (1.00:1 to 3.02:1)
  - ui.scrollbar: #f3ede7 raised to #908d89 (1.06:1 to 3.02:1)
  - ui.scrollbar_hot: #ece6e1 raised to #908c89 (1.13:1 to 3.02:1)
  - ui.accent: #907aa9 raised to #77658c (3.32:1 to 4.52:1)
  - syntax.function: #d7827e raised to #9e5f5d (2.60:1 to 4.52:1)
  - syntax.type: #56949f raised to #457780 (3.14:1 to 4.52:1)
  - syntax.constant: #d7827e raised to #9e5f5d (2.60:1 to 4.52:1)
  - syntax.string: #ea9d34 raised to #966521 (2.05:1 to 4.52:1)
  - syntax.number: #d7827e raised to #9e5f5d (2.60:1 to 4.52:1)
  - syntax.comment: #9893a5 raised to #726e7c (2.73:1 to 4.52:1)
  - syntax.tag: #56949f raised to #457780 (3.14:1 to 4.52:1)
  - syntax.attribute: #907aa9 raised to #7b6890 (3.47:1 to 4.52:1)
  - syntax.namespace: #56949f raised to #457780 (3.14:1 to 4.52:1)
  - syntax.macro: #d7827e raised to #9e5f5d (2.60:1 to 4.52:1)
  - syntax.label: #d7827e raised to #9e5f5d (2.60:1 to 4.52:1)
  - syntax.error: #b4637a raised to #a35a6f (3.84:1 to 4.52:1)
  - syntax.heading: #56949f raised to #457780 (3.14:1 to 4.52:1)
  - syntax.link: #ea9d34 raised to #966521 (2.05:1 to 4.52:1)
  - syntax.literal: #ea9d34 raised to #966521 (2.05:1 to 4.52:1)
  - syntax.function.builtin: #b4637a raised to #a35a6f (3.84:1 to 4.52:1)
  - syntax.variable.parameter: #907aa9 raised to #7b6890 (3.47:1 to 4.52:1)
  - syntax.markup.list: #797593 raised to #706d89 (4.02:1 to 4.52:1)
  - syntax.literal: not in the theme; as string
- **Rosé Pine**
  - ui.text_muted: #908caa raised to #928eab (4.41:1 to 4.52:1)
  - ui.caret: #6e6a86 raised to #817e96 (2.30:1 to 3.02:1)
  - ui.border: #191724 raised to #66656e (1.00:1 to 3.02:1)
  - ui.scrollbar: #383546 raised to #676471 (1.48:1 to 3.02:1)
  - ui.scrollbar_hot: #4a475c raised to #666475 (1.97:1 to 3.02:1)
  - syntax.keyword: #31748f raised to #5089a0 (3.38:1 to 4.52:1)
  - syntax.comment: #6e6a86 raised to #827f97 (3.42:1 to 4.52:1)
  - syntax.operator: #31748f raised to #5089a0 (3.38:1 to 4.52:1)
  - syntax.escape: #31748f raised to #5089a0 (3.38:1 to 4.52:1)
  - syntax.type.builtin: #31748f raised to #5089a0 (3.38:1 to 4.52:1)
  - syntax.literal: not in the theme; as string
- **Rosé Pine Moon**
  - ui.text_muted: #908caa raised to #9b98b3 (3.95:1 to 4.52:1)
  - ui.caret: #6e6a86 raised to #87849b (2.12:1 to 3.02:1)
  - ui.border: #232136 raised to #6d6c7a (1.00:1 to 3.02:1)
  - ui.scrollbar: #3d3a50 raised to #6e6b7c (1.43:1 to 3.02:1)
  - ui.scrollbar_hot: #4f4c64 raised to #6d6b7f (1.90:1 to 3.02:1)
  - syntax.keyword: #3e8fb0 raised to #4693b3 (4.29:1 to 4.52:1)
  - syntax.comment: #6e6a86 raised to #8b889f (3.03:1 to 4.52:1)
  - syntax.operator: #3e8fb0 raised to #4693b3 (4.29:1 to 4.52:1)
  - syntax.escape: #3e8fb0 raised to #4693b3 (4.29:1 to 4.52:1)
  - syntax.type.builtin: #3e8fb0 raised to #4693b3 (4.29:1 to 4.52:1)
  - syntax.literal: not in the theme; as string

## License

The colors are the upstream authors', under the MIT license: `LICENSE-rose-pine`.
