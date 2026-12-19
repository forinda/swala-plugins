# Plugin icons

Each plugin's `icon.svg` is shown by swala (0.6.0 and later) in its Plugins view and on its settings page.

Language logos are [Simple Icons](https://simpleicons.org) 16.41.0's paths (CC0-1.0), each filled with its brand color.
The logos themselves belong to their projects. They are used here only to say which language a plugin is for, as each
project's terms below allow. A plugin for a language never suggests that the language's project made it.

| Plugin | Logo | Its license or terms |
|---|---|---|
| bash | GNU Bash | MIT ([official-bash-logo](https://github.com/odb/official-bash-logo)) |
| css | CSS | [CSS-Next/logo.css](https://github.com/CSS-Next/logo.css): its repository's terms |
| dotenv | .ENV | [motdotla/dotenv](https://github.com/motdotla/dotenv): its repository's terms |
| html | HTML5 | CC BY 3.0, by the [W3C](https://www.w3.org/html/logo/) |
| javascript | JS | MIT ([voodootikigod/logo.js](https://github.com/voodootikigod/logo.js)) |
| markdown | Markdown mark | CC0-1.0 ([dcurtis/markdown-mark](https://github.com/dcurtis/markdown-mark)), drawn in grey so it reads on dark and light |
| python | Python | The PSF's [trademark usage policy](https://www.python.org/psf/trademarks/) ([logos](https://www.python.org/community/logos/)); one color, as Simple Icons draws it |
| typescript | TypeScript | Microsoft's [TypeScript branding](https://www.typescriptlang.org/branding) |
| clarusjs | clarusjs | MIT ([forinda/clarusjs](https://github.com/forinda/clarusjs)'s logo, its colors fixed for both themes and the outline behind its letters left out) |

The themes' icons are swatches drawn for this repository: their dark variant's background with its keyword, function
and string colors, and a corner of their light variant's. Pets' icon is a cat drawn for it. All three are under this
repository's MIT license. Vivid icons' is four of its own icons, from [Material Icon Theme for VS
Code](https://github.com/material-extensions/vscode-material-icon-theme) by Material Extensions (MIT, tinted; its
`LICENSE-material-icon-theme`).

An icon is an SVG swala can draw: paths and shapes, no text, masks, clip paths, filters, gradients or images, at
most 64 KiB (`swala --plugin check` says when it can't).
