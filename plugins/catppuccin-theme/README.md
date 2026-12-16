# Catppuccin

Catppuccin's four flavors: Latte for light, Mocha, Macchiato or Frappé for dark.

## Picking one

In the settings window (Ctrl+Comma, Theme), or in `~/.config/swala/config.json`:

```jsonc
"theme": "catppuccin-theme:mocha"             // Catppuccin Mocha
"theme": "catppuccin-theme:macchiato"         // Catppuccin Macchiato
"theme": "catppuccin-theme:frappe"            // Catppuccin Frappé
```

Each follows the desktop's light or dark color scheme; `{ "light": ..., "dark": ... }` picks one of each.

| Theme | Light | Dark |
|---|---|---|
| `catppuccin-theme:mocha` | Catppuccin Latte | Catppuccin Mocha |
| `catppuccin-theme:macchiato` | Catppuccin Latte | Catppuccin Macchiato |
| `catppuccin-theme:frappe` | Catppuccin Latte | Catppuccin Frappé |

## Where the colors come from

Catppuccin for VS Code (catppuccin/vscode), Open VSX Catppuccin.catppuccin-vsc 3.19.0.

Each theme file was made from the upstream VS Code theme: the window's colors from its workbench colors,
code colors from its token colors by TextMate scope (the most specific selector, as VS Code picks them),
semantic token colors where the scopes say nothing more specific.

## Changed for contrast

swala checks every theme against zui's contrast pairs (WCAG 2.2: 4.5:1 for text and code, 3:1 for borders,
scrollbars, the caret and warnings). Where the upstream color falls short it was mixed toward white (dark
variants) or black (light ones) just far enough, keeping its hue; a selection or hover too strong for the
text on it was eased toward the background instead.

- **Catppuccin Frappé**
  - ui.selection: #585d73 toward the background, #54596f (4.26:1 to 4.52:1)
  - ui.text_muted: #737994 raised to #a8abbc (1.61:1 to 3.02:1)
  - ui.text_muted: #a8abbc raised to #caccd6 (3.19:1 to 4.52:1)
  - ui.border: #626880 raised to #797e93 (2.23:1 to 3.02:1)
  - ui.scrollbar: #4e5368 raised to #7a7e8e (1.62:1 to 3.02:1)
  - ui.scrollbar_hot: #737994 raised to #777d97 (2.87:1 to 3.02:1)
  - ui.accent: #8caaee raised to #bbcdf5 (3.15:1 to 4.52:1)
  - syntax.error: not in the theme; as invalid
  - syntax.heading: not in the theme; as keyword
  - syntax.literal: not in the theme; as string
- **Catppuccin Latte**
  - ui.text_muted: #9ca0b0 raised to #757884 (1.81:1 to 3.02:1)
  - ui.text_muted: #757884 raised to #565861 (2.85:1 to 4.52:1)
  - ui.invalid: #d20f39 raised to #d00f39 (4.46:1 to 4.52:1)
  - ui.warning: #fe640b raised to #e2590a (2.45:1 to 3.02:1)
  - ui.caret: #dc8a78 raised to #a7695b (1.84:1 to 3.02:1)
  - ui.border: #acb0be raised to #828590 (1.78:1 to 3.02:1)
  - ui.scrollbar: #d1d4dc raised to #83848a (1.22:1 to 3.02:1)
  - ui.scrollbar_hot: #9ca0b0 raised to #818492 (2.14:1 to 3.02:1)
  - ui.accent: #1e66f5 raised to #1851c3 (3.18:1 to 4.52:1)
  - syntax.function: #1e66f5 raised to #1d63ed (4.34:1 to 4.52:1)
  - syntax.type: #df8e1d raised to #986114 (2.31:1 to 4.52:1)
  - syntax.constant: #fe640b raised to #bb4908 (2.64:1 to 4.52:1)
  - syntax.string: #40a02b raised to #327d22 (2.96:1 to 4.52:1)
  - syntax.number: #fe640b raised to #bb4908 (2.64:1 to 4.52:1)
  - syntax.comment: #7c7f93 raised to #6a6c7d (3.49:1 to 4.52:1)
  - syntax.operator: #179299 raised to #13797f (3.31:1 to 4.52:1)
  - syntax.punctuation: #7c7f93 raised to #6a6c7d (3.49:1 to 4.52:1)
  - syntax.property: #df8e1d raised to #986114 (2.31:1 to 4.52:1)
  - syntax.tag: #1e66f5 raised to #1d63ed (4.34:1 to 4.52:1)
  - syntax.attribute: #df8e1d raised to #986114 (2.31:1 to 4.52:1)
  - syntax.namespace: #df8e1d raised to #986114 (2.31:1 to 4.52:1)
  - syntax.macro: #1e66f5 raised to #1d63ed (4.34:1 to 4.52:1)
  - syntax.escape: #ea76cb raised to #a1518c (2.34:1 to 4.52:1)
  - syntax.link: #1e66f5 raised to #1d63ed (4.34:1 to 4.52:1)
  - syntax.literal: #40a02b raised to #327d22 (2.96:1 to 4.52:1)
  - syntax.variable.parameter: #e64553 raised to #c43b47 (3.48:1 to 4.52:1)
  - syntax.markup.list: #179299 raised to #13797f (3.31:1 to 4.52:1)
  - syntax.markup.quote: #ea76cb raised to #a1518c (2.34:1 to 4.52:1)
  - syntax.error: not in the theme; as invalid
  - syntax.heading: not in the theme; as keyword
  - syntax.literal: not in the theme; as string
- **Catppuccin Macchiato**
  - ui.text_muted: #6e738d raised to #a6a9b9 (1.53:1 to 3.02:1)
  - ui.text_muted: #a6a9b9 raised to #c0c3ce (3.41:1 to 4.52:1)
  - ui.border: #5b6078 raised to #6d7187 (2.38:1 to 3.02:1)
  - ui.scrollbar: #464a5f raised to #6e7282 (1.69:1 to 3.02:1)
  - ui.accent: #8aadf4 raised to #abc4f7 (3.55:1 to 4.52:1)
  - syntax.error: not in the theme; as invalid
  - syntax.heading: not in the theme; as keyword
  - syntax.literal: not in the theme; as string
- **Catppuccin Mocha**
  - ui.text_muted: #6c7086 raised to #a2a5b2 (1.53:1 to 3.02:1)
  - ui.text_muted: #a2a5b2 raised to #bdbfc8 (3.40:1 to 4.52:1)
  - ui.border: #585b70 raised to #66697c (2.46:1 to 3.02:1)
  - ui.scrollbar: #434557 raised to #686978 (1.74:1 to 3.02:1)
  - ui.accent: #89b4fa raised to #9dc1fb (3.97:1 to 4.52:1)
  - syntax.error: not in the theme; as invalid
  - syntax.heading: not in the theme; as keyword
  - syntax.literal: not in the theme; as string

## License

The colors are the upstream authors', under the MIT license: `LICENSE-catppuccin`.
