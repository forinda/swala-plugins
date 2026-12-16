# Gruvbox

Gruvbox, retro groove colors, light and dark, in medium, hard and soft contrast.

## Picking one

In the settings window (Ctrl+Comma, Theme), or in `~/.config/swala/config.json`:

```jsonc
"theme": "gruvbox-theme:medium"               // Gruvbox
"theme": "gruvbox-theme:hard"                 // Gruvbox Hard
"theme": "gruvbox-theme:soft"                 // Gruvbox Soft
```

Each follows the desktop's light or dark color scheme; `{ "light": ..., "dark": ... }` picks one of each.

| Theme | Light | Dark |
|---|---|---|
| `gruvbox-theme:medium` | Gruvbox Light Medium | Gruvbox Dark Medium |
| `gruvbox-theme:hard` | Gruvbox Light Hard | Gruvbox Dark Hard |
| `gruvbox-theme:soft` | Gruvbox Light Soft | Gruvbox Dark Soft |

## Where the colors come from

Gruvbox Theme for VS Code (jdinhify/vscode-theme-gruvbox), Open VSX jdinhlife.gruvbox 1.29.2; colors from morhetz/gruvbox (MIT/X11).

Each theme file was made from the upstream VS Code theme: the window's colors from its workbench colors,
code colors from its token colors by TextMate scope (the most specific selector, as VS Code picks them),
semantic token colors where the scopes say nothing more specific.

## Changed for contrast

swala checks every theme against zui's contrast pairs (WCAG 2.2: 4.5:1 for text and code, 3:1 for borders,
scrollbars, the caret and warnings). Where the upstream color falls short it was mixed toward white (dark
variants) or black (light ones) just far enough, keeping its hue; a selection or hover too strong for the
text on it was eased toward the background instead.

- **Gruvbox Dark Hard**
  - ui.selection_unfocused: #896825 toward the background, #775c24 (3.76:1 to 4.52:1)
  - ui.text_muted: #a89984 raised to #ab9d89 (2.88:1 to 3.02:1)
  - ui.text_muted: #ab9d89 raised to #e0dad3 (2.37:1 to 4.52:1)
  - ui.invalid: #cc241d raised to #da605b (3.00:1 to 4.52:1)
  - ui.border: #3c3836 raised to #6d6a68 (1.41:1 to 3.02:1)
  - ui.scrollbar: #413c3a raised to #6e6a68 (1.51:1 to 3.02:1)
  - ui.scrollbar_hot: #665c54 raised to #726961 (2.52:1 to 3.02:1)
  - ui.accent: #83a598 raised to #d1ded9 (2.33:1 to 4.52:1)
  - ui.on_accent: #ebdbb2 to #000000 on the accent
  - syntax.comment: #928374 raised to #938475 (4.47:1 to 4.52:1)
  - syntax.error: #cc241d raised to #da605b (3.00:1 to 4.52:1)
- **Gruvbox Dark Medium**
  - ui.selection_unfocused: #8a6a2a toward the background, #775d2a (3.67:1 to 4.52:1)
  - ui.text_muted: #a89984 raised to #afa18e (2.77:1 to 3.02:1)
  - ui.text_muted: #afa18e raised to #e1dcd5 (2.46:1 to 4.52:1)
  - ui.invalid: #cc241d raised to #dd6e69 (2.69:1 to 4.52:1)
  - ui.border: #3c3836 raised to #747270 (1.27:1 to 3.02:1)
  - ui.scrollbar: #433e3b raised to #75716f (1.40:1 to 3.02:1)
  - ui.scrollbar_hot: #665c54 raised to #797069 (2.26:1 to 3.02:1)
  - ui.accent: #83a598 raised to #d2dfda (2.31:1 to 4.52:1)
  - ui.on_accent: #ebdbb2 to #000000 on the accent
  - syntax.keyword: #fb4934 raised to #fb5441 (4.29:1 to 4.52:1)
  - syntax.comment: #928374 raised to #9b8d7f (4.02:1 to 4.52:1)
  - syntax.error: #cc241d raised to #dd6e69 (2.69:1 to 4.52:1)
- **Gruvbox Dark Soft**
  - ui.selection_unfocused: #8c6c2f toward the background, #765d2f (3.56:1 to 4.52:1)
  - ui.text_muted: #a89984 raised to #b2a592 (2.64:1 to 3.02:1)
  - ui.text_muted: #b2a592 raised to #e1dcd4 (2.57:1 to 4.52:1)
  - ui.invalid: #cc241d raised to #e07b77 (2.40:1 to 4.52:1)
  - ui.border: #3c3836 raised to #7c7978 (1.13:1 to 3.02:1)
  - ui.scrollbar: #46403d raised to #7d7977 (1.29:1 to 3.02:1)
  - ui.scrollbar_hot: #665c54 raised to #807871 (2.02:1 to 3.02:1)
  - ui.accent: #83a598 raised to #d2dfda (2.31:1 to 4.52:1)
  - ui.on_accent: #ebdbb2 to #000000 on the accent
  - syntax.keyword: #fb4934 raised to #fc6857 (3.82:1 to 4.52:1)
  - syntax.comment: #928374 raised to #a3968a (3.58:1 to 4.52:1)
  - syntax.property: #689d6a raised to #73a474 (4.14:1 to 4.52:1)
  - syntax.error: #cc241d raised to #e07b77 (2.40:1 to 4.52:1)
- **Gruvbox Light Hard**
  - ui.text_muted: #7c6f64 raised to #6c6057 (3.63:1 to 4.52:1)
  - ui.warning: #d79921 raised to #b7821c (2.25:1 to 3.02:1)
  - ui.border: #ebdbb2 raised to #978c72 (1.25:1 to 3.02:1)
  - ui.scrollbar: #e4d9b9 raised to #928b77 (1.28:1 to 3.02:1)
  - ui.scrollbar_hot: #bdae93 raised to #978b75 (1.98:1 to 3.02:1)
  - ui.on_accent: #3c3836 to #ffffff on the accent
  - syntax.function: #b57614 raised to #9a6411 (3.43:1 to 4.52:1)
  - syntax.type: #b57614 raised to #9a6411 (3.43:1 to 4.52:1)
  - syntax.string: #79740e raised to #77720e (4.42:1 to 4.52:1)
  - syntax.comment: #928374 raised to #796c60 (3.33:1 to 4.52:1)
  - syntax.punctuation: #7c6f64 raised to #7a6d62 (4.42:1 to 4.52:1)
  - syntax.property: #689d6a raised to #507952 (2.88:1 to 4.52:1)
  - syntax.attribute: #b57614 raised to #9a6411 (3.43:1 to 4.52:1)
  - syntax.namespace: #b57614 raised to #9a6411 (3.43:1 to 4.52:1)
  - syntax.macro: #b57614 raised to #9a6411 (3.43:1 to 4.52:1)
  - syntax.label: #b57614 raised to #9a6411 (3.43:1 to 4.52:1)
  - syntax.markup.list: #7c6f64 raised to #7a6d62 (4.42:1 to 4.52:1)
- **Gruvbox Light Medium**
  - ui.text_muted: #7c6f64 raised to #695e54 (3.53:1 to 4.52:1)
  - ui.warning: #d79921 raised to #b5811c (2.19:1 to 3.02:1)
  - ui.border: #ebdbb2 raised to #93896f (1.21:1 to 3.02:1)
  - ui.scrollbar: #e5d7b1 raised to #938a71 (1.26:1 to 3.02:1)
  - ui.scrollbar_hot: #bdae93 raised to #958974 (1.92:1 to 3.02:1)
  - ui.on_accent: #3c3836 to #ffffff on the accent
  - syntax.function: #b57614 raised to #966211 (3.33:1 to 4.52:1)
  - syntax.type: #b57614 raised to #966211 (3.33:1 to 4.52:1)
  - syntax.string: #79740e raised to #75700e (4.29:1 to 4.52:1)
  - syntax.comment: #928374 raised to #786b5f (3.24:1 to 4.52:1)
  - syntax.operator: #427b58 raised to #407856 (4.40:1 to 4.52:1)
  - syntax.punctuation: #7c6f64 raised to #776b60 (4.29:1 to 4.52:1)
  - syntax.property: #689d6a raised to #4f7750 (2.80:1 to 4.52:1)
  - syntax.tag: #427b58 raised to #407856 (4.40:1 to 4.52:1)
  - syntax.attribute: #b57614 raised to #966211 (3.33:1 to 4.52:1)
  - syntax.namespace: #b57614 raised to #966211 (3.33:1 to 4.52:1)
  - syntax.macro: #b57614 raised to #966211 (3.33:1 to 4.52:1)
  - syntax.label: #b57614 raised to #966211 (3.33:1 to 4.52:1)
  - syntax.literal: #427b58 raised to #407856 (4.40:1 to 4.52:1)
  - syntax.markup.list: #7c6f64 raised to #776b60 (4.29:1 to 4.52:1)
- **Gruvbox Light Soft**
  - ui.text_muted: #7c6f64 raised to #635850 (3.22:1 to 4.52:1)
  - ui.invalid: #cc241d raised to #c7231c (4.35:1 to 4.52:1)
  - ui.warning: #d79921 raised to #ab7a1a (1.97:1 to 3.02:1)
  - ui.border: #ebdbb2 raised to #8c826a (1.09:1 to 3.02:1)
  - ui.scrollbar: #e1d2ac raised to #8b826a (1.19:1 to 3.02:1)
  - ui.scrollbar_hot: #bdae93 raised to #8c816d (1.73:1 to 3.02:1)
  - ui.accent: #076678 raised to #076374 (4.37:1 to 4.52:1)
  - ui.on_accent: #3c3836 to #ffffff on the accent
  - syntax.function: #b57614 raised to #8d5c10 (3.00:1 to 4.52:1)
  - syntax.type: #b57614 raised to #8d5c10 (3.00:1 to 4.52:1)
  - syntax.string: #79740e raised to #6e690d (3.87:1 to 4.52:1)
  - syntax.comment: #928374 raised to #706459 (2.92:1 to 4.52:1)
  - syntax.operator: #427b58 raised to #3d7151 (3.97:1 to 4.52:1)
  - syntax.punctuation: #7c6f64 raised to #6f645a (3.87:1 to 4.52:1)
  - syntax.property: #689d6a raised to #496e4b (2.52:1 to 4.52:1)
  - syntax.tag: #427b58 raised to #3d7151 (3.97:1 to 4.52:1)
  - syntax.attribute: #b57614 raised to #8d5c10 (3.00:1 to 4.52:1)
  - syntax.namespace: #b57614 raised to #8d5c10 (3.00:1 to 4.52:1)
  - syntax.macro: #b57614 raised to #8d5c10 (3.00:1 to 4.52:1)
  - syntax.label: #b57614 raised to #8d5c10 (3.00:1 to 4.52:1)
  - syntax.error: #cc241d raised to #c7231c (4.35:1 to 4.52:1)
  - syntax.literal: #427b58 raised to #3d7151 (3.97:1 to 4.52:1)
  - syntax.markup.list: #7c6f64 raised to #6f645a (3.87:1 to 4.52:1)

## License

The colors are the upstream authors', under the MIT license: `LICENSE-vscode-theme-gruvbox`.
