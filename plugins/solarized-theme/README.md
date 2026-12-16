# Solarized

Solarized, Ethan Schoonover's sixteen colors, light and dark.

## Picking one

In the settings window (Ctrl+Comma, Theme), or in `~/.config/swala/config.json`:

```jsonc
"theme": "solarized-theme:solarized"          // Solarized
```

Each follows the desktop's light or dark color scheme; `{ "light": ..., "dark": ... }` picks one of each.

| Theme | Light | Dark |
|---|---|---|
| `solarized-theme:solarized` | Solarized Light | Solarized Dark |

## Where the colors come from

VS Code 1.151.0, extensions/theme-solarized-dark and theme-solarized-light; the palette from altercation/solarized.

Each theme file was made from the upstream VS Code theme: the window's colors from its workbench colors,
code colors from its token colors by TextMate scope (the most specific selector, as VS Code picks them),
semantic token colors where the scopes say nothing more specific.

## Changed for contrast

swala checks every theme against zui's contrast pairs (WCAG 2.2: 4.5:1 for text and code, 3:1 for borders,
scrollbars, the caret and warnings). Where the upstream color falls short it was mixed toward white (dark
variants) or black (light ones) just far enough, keeping its hue; a selection or hover too strong for the
text on it was eased toward the background instead.

- **Solarized Dark**
  - ui.selection: #274642 toward the background, #052e38 (3.25:1 to 4.52:1)
  - ui.selection_unfocused: #004e61 toward the background, #002f3a (2.94:1 to 4.52:1)
  - ui.control: #003847 toward the background, #002e3b (4.01:1 to 4.52:1)
  - ui.control_hover: #003d4c toward the background, #002f3a (3.75:1 to 4.52:1)
  - ui.caret: #d30102 raised to #db2f2f (2.57:1 to 3.02:1)
  - ui.border: #2b2b4a raised to #6f6f84 (1.11:1 to 3.02:1)
  - ui.scrollbar: #34555c raised to #5a757b (1.86:1 to 3.02:1)
  - ui.scrollbar_hot: #48656b raised to #5b757a (2.39:1 to 3.02:1)
  - ui.accent: #1f827c raised to #529e9a (3.09:1 to 4.52:1)
  - syntax.function: #268bd2 raised to #3794d6 (4.08:1 to 4.52:1)
  - syntax.type: #cb4b16 raised to #d67249 (3.26:1 to 4.52:1)
  - syntax.variable: #268bd2 raised to #3794d6 (4.08:1 to 4.52:1)
  - syntax.number: #d33682 raised to #dd649e (3.30:1 to 4.52:1)
  - syntax.comment: #586e75 raised to #7f9095 (2.79:1 to 4.52:1)
  - syntax.property: #268bd2 raised to #3794d6 (4.08:1 to 4.52:1)
  - syntax.tag: #268bd2 raised to #3794d6 (4.08:1 to 4.52:1)
  - syntax.namespace: #cb4b16 raised to #d67249 (3.26:1 to 4.52:1)
  - syntax.macro: #268bd2 raised to #3794d6 (4.08:1 to 4.52:1)
  - syntax.escape: #cb4b16 raised to #d67249 (3.26:1 to 4.52:1)
  - syntax.error: #dc322f raised to #e56563 (3.25:1 to 4.52:1)
  - syntax.heading: #268bd2 raised to #3794d6 (4.08:1 to 4.52:1)
  - syntax.emphasis: #d33682 raised to #dd649e (3.30:1 to 4.52:1)
  - syntax.strong: #d33682 raised to #dd649e (3.30:1 to 4.52:1)
  - syntax.string.regexp: #dc322f raised to #e56563 (3.25:1 to 4.52:1)
  - syntax.string.special: #dc322f raised to #e56563 (3.25:1 to 4.52:1)
  - ui.on_accent: not in the theme; derived
  - ui.scrollbar: not in the theme; derived
  - ui.scrollbar_hot: not in the theme; derived
  - ui.warning: not in the theme; derived
- **Solarized Light**
  - ui.selection: #eee8d5 set to the background
  - ui.selection_unfocused: #ebe7d7 set to the background
  - ui.control: #ddd6c1 set to the background
  - ui.control_hover: #f5ebd0 set to the background
  - ui.surface: #eee8d5 set to the background
  - ui.text: #657b83 raised to #5f747c (4.13:1 to 4.52:1)
  - ui.invalid: #e51400 raised to #e11400 (4.39:1 to 4.52:1)
  - ui.warning: #bf8803 raised to #b98403 (2.89:1 to 3.02:1)
  - ui.border: #ddd6c1 raised to #938e80 (1.35:1 to 3.02:1)
  - ui.scrollbar: #c0c5bd raised to #8c8f89 (1.63:1 to 3.02:1)
  - ui.scrollbar_hot: #a9b2ae raised to #888f8c (2.01:1 to 3.02:1)
  - ui.accent: #b49471 raised to #846d53 (2.63:1 to 4.52:1)
  - syntax.keyword: #859900 raised to #687800 (2.97:1 to 4.52:1)
  - syntax.function: #268bd2 raised to #2076b3 (3.41:1 to 4.52:1)
  - syntax.type: #cb4b16 raised to #c34815 (4.27:1 to 4.52:1)
  - syntax.variable: #268bd2 raised to #2076b3 (3.41:1 to 4.52:1)
  - syntax.constant: #b58900 raised to #8d6b00 (2.98:1 to 4.52:1)
  - syntax.string: #2aa198 raised to #207d76 (2.93:1 to 4.52:1)
  - syntax.number: #d33682 raised to #c9337c (4.21:1 to 4.52:1)
  - syntax.comment: #93a1a1 raised to #697272 (2.48:1 to 4.52:1)
  - syntax.operator: #859900 raised to #687800 (2.97:1 to 4.52:1)
  - syntax.punctuation: #657b83 raised to #5f747c (4.13:1 to 4.52:1)
  - syntax.property: #268bd2 raised to #2076b3 (3.41:1 to 4.52:1)
  - syntax.tag: #268bd2 raised to #2076b3 (3.41:1 to 4.52:1)
  - syntax.attribute: #93a1a1 raised to #697272 (2.48:1 to 4.52:1)
  - syntax.namespace: #cb4b16 raised to #c34815 (4.27:1 to 4.52:1)
  - syntax.macro: #268bd2 raised to #2076b3 (3.41:1 to 4.52:1)
  - syntax.escape: #cb4b16 raised to #c34815 (4.27:1 to 4.52:1)
  - syntax.label: #657b83 raised to #5f747c (4.13:1 to 4.52:1)
  - syntax.error: #dc322f raised to #d5302e (4.29:1 to 4.52:1)
  - syntax.heading: #268bd2 raised to #2076b3 (3.41:1 to 4.52:1)
  - syntax.emphasis: #d33682 raised to #c9337c (4.21:1 to 4.52:1)
  - syntax.strong: #d33682 raised to #c9337c (4.21:1 to 4.52:1)
  - syntax.link: #2aa198 raised to #207d76 (2.93:1 to 4.52:1)
  - syntax.literal: #2aa198 raised to #207d76 (2.93:1 to 4.52:1)
  - syntax.type.builtin: #859900 raised to #687800 (2.97:1 to 4.52:1)
  - syntax.string.regexp: #dc322f raised to #d5302e (4.29:1 to 4.52:1)
  - syntax.string.special: #dc322f raised to #d5302e (4.29:1 to 4.52:1)
  - syntax.markup.list: #b58900 raised to #8d6b00 (2.98:1 to 4.52:1)
  - syntax.markup.quote: #859900 raised to #687800 (2.97:1 to 4.52:1)
  - ui.selection_unfocused: not in the theme; derived
  - ui.on_accent: not in the theme; derived
  - ui.scrollbar: not in the theme; derived
  - ui.scrollbar_hot: not in the theme; derived
  - ui.invalid: not in the theme; derived
  - ui.warning: not in the theme; derived

## License

The colors are the upstream authors', under the MIT license: `LICENSE-solarized`, `LICENSE-vscode`.
