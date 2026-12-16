# GitHub

GitHub's themes: default, dimmed, high contrast, colorblind and classic, light and dark.

## Picking one

In the settings window (Ctrl+Comma, Theme), or in `~/.config/swala/config.json`:

```jsonc
"theme": "github-theme:default"               // GitHub
"theme": "github-theme:dimmed"                // GitHub Dimmed
"theme": "github-theme:high-contrast"         // GitHub High Contrast
"theme": "github-theme:colorblind"            // GitHub Colorblind
"theme": "github-theme:classic"               // GitHub Classic
```

Each follows the desktop's light or dark color scheme; `{ "light": ..., "dark": ... }` picks one of each.

| Theme | Light | Dark |
|---|---|---|
| `github-theme:default` | GitHub Light Default | GitHub Dark Default |
| `github-theme:dimmed` | GitHub Light Default | GitHub Dark Dimmed |
| `github-theme:high-contrast` | GitHub Light High Contrast | GitHub Dark High Contrast |
| `github-theme:colorblind` | GitHub Light Colorblind | GitHub Dark Colorblind |
| `github-theme:classic` | GitHub Light | GitHub Dark |

## Where the colors come from

GitHub Theme for VS Code (primer/github-vscode-theme), Open VSX GitHub.github-vscode-theme 6.6.1.

Each theme file was made from the upstream VS Code theme: the window's colors from its workbench colors,
code colors from its token colors by TextMate scope (the most specific selector, as VS Code picks them),
semantic token colors where the scopes say nothing more specific.

## Changed for contrast

swala checks every theme against zui's contrast pairs (WCAG 2.2: 4.5:1 for text and code, 3:1 for borders,
scrollbars, the caret and warnings). Where the upstream color falls short it was mixed toward white (dark
variants) or black (light ones) just far enough, keeping its hue; a selection or hover too strong for the
text on it was eased toward the background instead.

- **GitHub Dark**
  - ui.text_muted: #959da5 raised to #a0a7ae (2.69:1 to 3.02:1)
  - ui.text_muted: #a0a7ae raised to #aab1b7 (4.04:1 to 4.52:1)
  - ui.border: #1b1f23 raised to #707376 (1.06:1 to 3.02:1)
  - ui.scrollbar: #3a4047 raised to #6e7378 (1.40:1 to 3.02:1)
  - ui.scrollbar_hot: #40464d raised to #6e7378 (1.54:1 to 3.02:1)
  - ui.on_accent: #dcffe4 to #000000 on the accent
  - syntax.comment: #6a737d raised to #899198 (3.05:1 to 4.52:1)
- **GitHub Dark Colorblind**
  - ui.text_muted: #9198a1 raised to #cbced2 (2.47:1 to 4.52:1)
  - ui.caret: #4493f8 raised to #6dabfa (2.32:1 to 3.02:1)
  - ui.border: #3d444d raised to #5b6169 (1.92:1 to 3.02:1)
  - ui.scrollbar: #45494f raised to #5e6166 (2.09:1 to 3.02:1)
  - ui.scrollbar_hot: #4b5055 raised to #5d6266 (2.32:1 to 3.02:1)
  - ui.accent: #4493f8 raised to #add0fc (2.32:1 to 4.52:1)
  - ui.on_accent: #ffffff to #000000 on the accent
  - ui.selection: not in the theme; derived
  - ui.warning: not in the theme; derived
- **GitHub Dark Default**
  - ui.text_muted: #9198a1 raised to #cacdd1 (2.50:1 to 4.52:1)
  - ui.caret: #4493f8 raised to #6baaf9 (2.35:1 to 3.02:1)
  - ui.border: #3d444d raised to #5b6169 (1.92:1 to 3.02:1)
  - ui.scrollbar: #45494f raised to #5e6166 (2.09:1 to 3.02:1)
  - ui.scrollbar_hot: #4b5055 raised to #5d6266 (2.32:1 to 3.02:1)
  - ui.accent: #4493f8 raised to #accffc (2.35:1 to 4.52:1)
  - ui.on_accent: #ffffff to #000000 on the accent
  - ui.selection: not in the theme; derived
  - ui.warning: not in the theme; derived
- **GitHub Dark Dimmed**
  - ui.text_muted: #9198a1 raised to #9ea4ac (2.63:1 to 3.02:1)
  - ui.text_muted: #9ea4ac raised to #c9cdd1 (2.89:1 to 4.52:1)
  - ui.invalid: #e5534b raised to #e8645d (4.02:1 to 4.52:1)
  - ui.caret: #539bf5 raised to #6eabf7 (2.55:1 to 3.02:1)
  - ui.border: #3d444d raised to #6c7178 (1.51:1 to 3.02:1)
  - ui.scrollbar: #4a5057 raised to #6c7176 (1.83:1 to 3.02:1)
  - ui.scrollbar_hot: #50555c raised to #6d7177 (1.98:1 to 3.02:1)
  - ui.accent: #539bf5 raised to #adcffa (2.55:1 to 4.52:1)
  - ui.on_accent: #ffffff to #000000 on the accent
  - ui.selection: not in the theme; derived
  - ui.warning: not in the theme; derived
- **GitHub Dark High Contrast**
  - ui.scrollbar: #43474d raised to #595d62 (2.20:1 to 3.02:1)
  - ui.scrollbar_hot: #4a4e53 raised to #585c60 (2.45:1 to 3.02:1)
  - ui.on_accent: #ffffff to #000000 on the accent
  - ui.warning: not in the theme; derived
- **GitHub Light**
  - ui.warning: #f9c513 raised to #af8b0d (1.51:1 to 3.02:1)
  - ui.border: #e1e4e8 raised to #8d8e91 (1.20:1 to 3.02:1)
  - ui.scrollbar: #eff0f0 raised to #8e8e8e (1.07:1 to 3.02:1)
  - ui.scrollbar_hot: #e9eaeb raised to #8e8f8f (1.13:1 to 3.02:1)
  - syntax.variable.parameter: #e36209 raised to #c35408 (3.49:1 to 4.52:1)
  - syntax.markup.list: #e36209 raised to #c35408 (3.49:1 to 4.52:1)
- **GitHub Light Colorblind**
  - ui.warning: #bf8803 raised to #bb8503 (2.93:1 to 3.02:1)
  - ui.border: #d1d9e0 raised to #8b9095 (1.34:1 to 3.02:1)
  - ui.scrollbar: #edeeef raised to #8f8f90 (1.09:1 to 3.02:1)
  - ui.scrollbar_hot: #e9eaec raised to #8e8f90 (1.13:1 to 3.02:1)
  - ui.accent: #0969da raised to #0967d7 (4.44:1 to 4.52:1)
  - ui.selection: not in the theme; derived
  - ui.warning: not in the theme; derived
- **GitHub Light Default**
  - ui.warning: #bf8803 raised to #bb8503 (2.93:1 to 3.02:1)
  - ui.border: #d1d9e0 raised to #8b9095 (1.34:1 to 3.02:1)
  - ui.scrollbar: #edeeef raised to #8f8f90 (1.09:1 to 3.02:1)
  - ui.scrollbar_hot: #e9eaec raised to #8e8f90 (1.13:1 to 3.02:1)
  - ui.accent: #0969da raised to #0968d8 (4.47:1 to 4.52:1)
  - ui.selection: not in the theme; derived
  - ui.warning: not in the theme; derived
- **GitHub Light High Contrast**
  - ui.selection: #25292e toward the background, #75787b (1.40:1 to 4.52:1)
  - ui.selection_unfocused: #454c54 toward the background, #72777d (2.36:1 to 4.52:1)
  - ui.text_muted: #454c54 raised to #2b2f34 (1.96:1 to 3.02:1)
  - ui.text_muted: #2b2f34 raised to #040405 (2.98:1 to 4.52:1)
  - ui.warning: #bf8803 raised to #b68203 (2.77:1 to 3.02:1)
  - ui.caret: #023b95 raised to #012969 (2.26:1 to 3.02:1)
  - ui.scrollbar: #edeeef raised to #8b8b8c (1.03:1 to 3.02:1)
  - ui.scrollbar_hot: #e9eaec raised to #8a8b8c (1.07:1 to 3.02:1)
  - ui.accent: #023b95 raised to #00050d (2.26:1 to 4.52:1)
  - ui.warning: not in the theme; derived

## License

The colors are the upstream authors', under the MIT license: `LICENSE-github-vscode-theme`.
