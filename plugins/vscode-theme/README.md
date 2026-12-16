# VS Code Themes

VS Code's other built-in themes: Light+ and Dark+, Light and Dark (Visual Studio), and the High Contrast pair.

swala's own default theme is VS Code's Dark Modern and Light Modern; this plugin brings the rest of VS Code's built-in set. swala follows VS Code's colors; it isn't VS Code.

## Picking one

In the settings window (Ctrl+Comma, Theme), or in `~/.config/swala/config.json`:

```jsonc
"theme": "vscode-theme:plus"                  // VS Code Light+ and Dark+
"theme": "vscode-theme:classic"               // Visual Studio Light and Dark
"theme": "vscode-theme:high-contrast"         // VS Code High Contrast
```

Each follows the desktop's light or dark color scheme; `{ "light": ..., "dark": ... }` picks one of each.

| Theme | Light | Dark |
|---|---|---|
| `vscode-theme:plus` | Light+ | Dark+ |
| `vscode-theme:classic` | Light (Visual Studio) | Dark (Visual Studio) |
| `vscode-theme:high-contrast` | Light High Contrast | Dark High Contrast |

## Where the colors come from

VS Code 1.151.0, extensions/theme-defaults/themes (dark_plus, light_plus, dark_vs, light_vs, hc_black, hc_light).

Each theme file was made from the upstream VS Code theme: the window's colors from its workbench colors,
code colors from its token colors by TextMate scope (the most specific selector, as VS Code picks them),
semantic token colors where the scopes say nothing more specific.

## Changed for contrast

swala checks every theme against zui's contrast pairs (WCAG 2.2: 4.5:1 for text and code, 3:1 for borders,
scrollbars, the caret and warnings). Where the upstream color falls short it was mixed toward white (dark
variants) or black (light ones) just far enough, keeping its hue; a selection or hover too strong for the
text on it was eased toward the background instead.

- **Dark High Contrast**
  - ui.selection: #ffffff toward the background, #767676 (1.00:1 to 4.52:1)
  - ui.text_muted: #b2b2b2 raised to #d3d3d3 (2.14:1 to 3.02:1)
  - ui.border: #595959 raised to #5a5a5a (3.00:1 to 3.02:1)
  - ui.text_muted: not in the theme; derived
  - ui.accent: not in the theme; derived
  - ui.caret: not in the theme; derived
  - ui.selection_unfocused: not in the theme; derived
  - ui.border: not in the theme; derived
  - ui.control: not in the theme; derived
  - ui.control_hover: not in the theme; derived
  - ui.on_accent: not in the theme; derived
  - ui.scrollbar: not in the theme; derived
  - ui.scrollbar_hot: not in the theme; derived
  - ui.invalid: not in the theme; derived
  - ui.warning: not in the theme; derived
  - syntax.literal: not in the theme; as string
- **Dark+**
  - ui.text_muted: #a6a6a6 raised to #a7a7a7 (4.48:1 to 4.52:1)
  - ui.border: #5e5e5e raised to #696969 (2.57:1 to 3.02:1)
  - ui.scrollbar: #676767 raised to #696969 (2.95:1 to 3.02:1)
  - ui.accent: not in the theme; derived
  - ui.caret: not in the theme; derived
  - ui.selection: not in the theme; derived
  - ui.border: not in the theme; derived
  - ui.control: not in the theme; derived
  - ui.control_hover: not in the theme; derived
  - ui.on_accent: not in the theme; derived
  - ui.scrollbar: not in the theme; derived
  - ui.scrollbar_hot: not in the theme; derived
  - ui.invalid: not in the theme; derived
  - ui.warning: not in the theme; derived
- **Dark (Visual Studio)**
  - ui.text_muted: #a6a6a6 raised to #a7a7a7 (4.48:1 to 4.52:1)
  - ui.border: #5e5e5e raised to #696969 (2.57:1 to 3.02:1)
  - ui.scrollbar: #676767 raised to #696969 (2.95:1 to 3.02:1)
  - ui.accent: not in the theme; derived
  - ui.caret: not in the theme; derived
  - ui.selection: not in the theme; derived
  - ui.border: not in the theme; derived
  - ui.control: not in the theme; derived
  - ui.control_hover: not in the theme; derived
  - ui.on_accent: not in the theme; derived
  - ui.scrollbar: not in the theme; derived
  - ui.scrollbar_hot: not in the theme; derived
  - ui.invalid: not in the theme; derived
  - ui.warning: not in the theme; derived
- **Light High Contrast**
  - ui.border: #5e5e5e raised to #696969 (2.57:1 to 3.02:1)
  - ui.scrollbar: #676767 raised to #696969 (2.95:1 to 3.02:1)
  - syntax.keyword: #b5200d raised to #cd695c (2.52:1 to 4.52:1)
  - syntax.function: #5e2cbc raised to #9575d3 (2.03:1 to 4.52:1)
  - syntax.type: #185e73 raised to #5b8d9b (2.29:1 to 4.52:1)
  - syntax.variable: #001080 raised to #7a82bd (1.10:1 to 4.52:1)
  - syntax.constant: #02715d raised to #3f9384 (2.80:1 to 4.52:1)
  - syntax.string: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.number: #096d48 raised to #489377 (2.61:1 to 4.52:1)
  - syntax.comment: #515151 raised to #868686 (2.10:1 to 4.52:1)
  - syntax.operator: #000000 raised to #878787 (1.26:1 to 4.52:1)
  - syntax.property: #264f78 raised to #6d89a4 (1.96:1 to 4.52:1)
  - syntax.tag: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.attribute: #264f78 raised to #6d89a4 (1.96:1 to 4.52:1)
  - syntax.namespace: #185e73 raised to #5b8d9b (2.29:1 to 4.52:1)
  - syntax.macro: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.escape: #ee0000 raised to #f34444 (3.68:1 to 4.52:1)
  - syntax.label: #000000 raised to #878787 (1.26:1 to 4.52:1)
  - syntax.error: #b5200d raised to #cd695c (2.52:1 to 4.52:1)
  - syntax.heading: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.emphasis: #800080 raised to #b66cb6 (1.77:1 to 4.52:1)
  - syntax.strong: #000080 raised to #8080c0 (1.04:1 to 4.52:1)
  - syntax.link: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.literal: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.keyword.storage: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.variable.builtin: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.constant.builtin: #0f4a85 raised to #638ab0 (1.86:1 to 4.52:1)
  - syntax.string.regexp: #811f3f raised to #b17588 (1.75:1 to 4.52:1)
  - syntax.string.special: #811f3f raised to #b17588 (1.75:1 to 4.52:1)
  - syntax.markup.list: #0451a5 raised to #5489c2 (2.16:1 to 4.52:1)
  - ui.surface: not in the theme; derived
  - ui.text_muted: not in the theme; derived
  - ui.accent: not in the theme; derived
  - ui.caret: not in the theme; derived
  - ui.selection: not in the theme; derived
  - ui.selection_unfocused: not in the theme; derived
  - ui.border: not in the theme; derived
  - ui.control: not in the theme; derived
  - ui.control_hover: not in the theme; derived
  - ui.on_accent: not in the theme; derived
  - ui.scrollbar: not in the theme; derived
  - ui.scrollbar_hot: not in the theme; derived
  - ui.invalid: not in the theme; derived
  - ui.warning: not in the theme; derived
- **Light+**
  - ui.border: #a6a6a6 raised to #949494 (2.43:1 to 3.02:1)
  - ui.scrollbar: #999999 raised to #949494 (2.85:1 to 3.02:1)
  - ui.accent: not in the theme; derived
  - ui.caret: not in the theme; derived
  - ui.selection: not in the theme; derived
  - ui.border: not in the theme; derived
  - ui.control: not in the theme; derived
  - ui.on_accent: not in the theme; derived
  - ui.scrollbar: not in the theme; derived
  - ui.scrollbar_hot: not in the theme; derived
  - ui.invalid: not in the theme; derived
  - ui.warning: not in the theme; derived
- **Light (Visual Studio)**
  - ui.border: #a6a6a6 raised to #949494 (2.43:1 to 3.02:1)
  - ui.scrollbar: #999999 raised to #949494 (2.85:1 to 3.02:1)
  - ui.accent: not in the theme; derived
  - ui.caret: not in the theme; derived
  - ui.selection: not in the theme; derived
  - ui.border: not in the theme; derived
  - ui.control: not in the theme; derived
  - ui.on_accent: not in the theme; derived
  - ui.scrollbar: not in the theme; derived
  - ui.scrollbar_hot: not in the theme; derived
  - ui.invalid: not in the theme; derived
  - ui.warning: not in the theme; derived

## License

The colors are the upstream authors', under the MIT license: `LICENSE-vscode`.
