#!/usr/bin/env python3
"""Builds plugins/vivid-icons from a checkout of Material Icon Theme (MIT).

    python3 tools/vivid-icons.py <path to vscode-material-icon-theme>

Reads its mapping (src/core/icons/fileIcons.ts, folderIcons.ts) and its SVGs,
and writes plugins/vivid-icons/icons/vivid.json (an Iconify JSON set) and the
set's maps in plugins/vivid-icons/plugin.json. The icons are Material's,
changed so swala draws them and so they're this set's own:

- every color turned a little in hue and saturation (`tint`);
- a gradient drawn as its middle stop's color, clip paths left out (swala
  draws neither);
- open folders made as Material makes them (its open folder's shape in
  place of the closed one's); light-theme variants as `<name>-light`;
- icon packs' icons and build-time clones left out.

Its maps (swala >=0.6.1): Material's extensions, file names and folder names,
`.config/` names and folder paths as glob rules, VS Code's language ids as
`languages`. swala keeps at most 4,096 entries per map and 1,024 rules: taken
in `popular` order first, then Material's. Plain Python 3, nothing to install.
"""
import colorsys
import json
import os
import re
import sys

UPSTREAM = "https://github.com/material-extensions/vscode-material-icon-theme"
MAX_ENTRIES = 4096
MAX_GLOBS = 1024
# Icons from elsewhere, in tools/vivid-extras/ (<name>.svg, <name>-light.svg),
# over Material's for the same keys. Sources and licenses: tools/vivid-extras/README.md.
EXTRAS = {
    "tscl": {"types": [".tscl"], "languages": ["tscl"], "light": True},
}
FOLDER_FORMS = [("", ""), (".", ""), ("_", ""), ("__", "__"), ("-", "")]
MAX_MANIFEST = 2 * 1024 * 1024  # plugin.max_manifest (swala 0.6.1)
MAX_SET = 8 << 20  # icon_set.max_bytes
PREFIX = "vivid"

# Languages and tools most people open first: their icons win a place in
# each map before the rest. Material's icon names.
popular = """
javascript typescript python java c cpp csharp go rust php ruby swift kotlin
dart scala r lua perl haskell elixir erlang clojure fsharp ocaml julia nim zig
crystal groovy powershell console html css sass less stylus json yaml toml xml
markdown database graphql docker vue svelte react react_ts astro angular
assembly cobol fortran matlab objective-c objective-cpp vlang d solidity prisma
terraform nix haxe purescript elm rescript reason gleam coffee tex lisp racket
scheme prolog ada visualstudio apex abap verilog cuda proto svg image settings
cmake gradle maven bazel jinja handlebars pug twig liquid razor mojo odin hack
tcl godot unity wasm makefile git npm yarn pnpm bun deno nodejs eslint prettier
babel webpack vite rollup tsconfig jest vitest lock license readme changelog
log document pdf font zip certificate key env editorconfig shader opam
""".split()


def ts_to_json(t):
    """A TypeScript object or array literal of strings, lists, booleans and
    enum members (as their names) as JSON."""
    t = re.sub(r"//[^\n]*", "", t)
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    t = re.sub(r"(FileNamePattern|IconPack)\.(\w+)", r'"\2"', t)
    t = re.sub(r"'((?:[^'\\]|\\.)*)'", lambda m: json.dumps(m.group(1).replace("\\'", "'")), t)
    t = re.sub(r"([{,]\s*)([A-Za-z_]\w*)\s*:", r'\1"\2":', t)
    t = re.sub(r",(\s*[}\]])", r"\1", t)
    return json.loads(t)


def bracketed(text, start):
    """The `[...]` starting at `start`, brackets balanced."""
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "[":
            depth += 1
        elif text[i] == "]":
            depth -= 1
            if depth == 0:
                return text[start : i + 1]
    raise ValueError("unbalanced")


ECMA = ["js", "mjs", "cjs", "ts", "mts", "cts"]
CONF = ["json", "jsonc", "json5", "yaml", "yml", "toml"]


def expand(patterns):
    """Material's file name patterns as names (its patterns/patterns.ts);
    `.config/` ones left out (swala matches a file's own name)."""
    out = []
    for name, p in patterns.items():
        p = p.lower()
        if p == "ecmascript":
            out += [f"{name}.{e}" for e in ECMA]
        elif p == "configuration":
            out += [f"{name}.{e}" for e in CONF]
        elif p == "nodeecosystem":
            out += [f"{name}.{e}" for e in ECMA + CONF]
        elif p == "cosmiconfig":
            out += [f".{name}rc"] + [f".{name}rc.{e}" for e in CONF + ECMA]
            out += [f"{name}.config.{e}" for e in ECMA + CONF]
        elif p == "yaml":
            out += [f"{name}.yaml", f"{name}.yml"]
        elif p == "dotfile":
            out += [f".{name}", name]
    return out


def tint(hexcolor):
    """A color turned 12° in hue and a little more saturated: this set's own."""
    h = hexcolor.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    r, g, b = (int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))
    hh, ll, ss = colorsys.rgb_to_hls(r, g, b)
    if ss > 0.08:  # greys stay grey
        hh = (hh + 12 / 360) % 1
        ss = min(1, ss * 1.08)
    r, g, b = colorsys.hls_to_rgb(hh, ll, ss)
    return "#%02x%02x%02x" % tuple(round(c * 255) for c in (r, g, b))


def drawable(svg, tinted=True):
    """`svg` with its gradients as one color and its clip paths left out,
    every color tinted (unless not `tinted`); (body, width, height) for Iconify."""
    stops = {}
    for m in re.finditer(r"<(linearGradient|radialGradient)\b[^>]*\bid=\"([^\"]+)\"[^>]*>(.*?)</\1>", svg, re.S):
        colors = re.findall(r"stop-color=\"(#[0-9a-fA-F]{3,6})\"", m.group(3))
        stops[m.group(2)] = colors[len(colors) // 2] if colors else "#808080"
    # A gradient that inherits another's stops (xlink:href).
    for m in re.finditer(r"<(linearGradient|radialGradient)\b[^>]*\bid=\"([^\"]+)\"[^>]*(?:xlink:)?href=\"#([^\"]+)\"[^>]*/?>", svg):
        stops.setdefault(m.group(2), stops.get(m.group(3), "#808080"))
    # Self-closing ones (inheriting stops) first, so a stop's `/>` doesn't end one.
    svg = re.sub(r"<(?:linearGradient|radialGradient)\b[^>]*/>", "", svg)
    svg = re.sub(r"<(linearGradient|radialGradient)\b[^>]*>.*?</\1>", "", svg, flags=re.S)
    svg = re.sub(r"<clipPath\b.*?</clipPath>", "", svg, flags=re.S)
    svg = re.sub(r"\sclip-path=\"[^\"]*\"", "", svg)
    svg = re.sub(r"url\(#([^)]+)\)", lambda m: stops.get(m.group(1), "#808080"), svg)
    svg = re.sub(r"<defs>\s*</defs>|<defs/>", "", svg)
    if tinted:
        svg = re.sub(r"#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b(?![0-9a-fA-F])", lambda m: tint(m.group(0)), svg)
    m = re.search(r"<svg\b([^>]*)>(.*)</svg>", svg, re.S)
    vb = re.search(r"viewBox=\"([^\"]+)\"", m.group(1)).group(1).split()
    x, y, w, h = (float(v) for v in vb)
    body = m.group(2).strip()
    # The root's paint (`fill="none"` most often) goes on a group, as the body
    # alone would lose it.
    paint = re.findall(r'\s((?:fill|stroke|stroke-width|stroke-linecap|stroke-linejoin|fill-rule|clip-rule)="[^"]*")', m.group(1))
    if paint:
        body = f'<g {" ".join(paint)}>{body}</g>'
    if x or y:
        body = f'<g transform="translate({-x:g} {-y:g})">{body}</g>'
    return body, w, h


def main(material):
    icons_dir = os.path.join(material, "icons")
    src = os.path.join(material, "src", "core", "icons")
    f = open(os.path.join(src, "fileIcons.ts")).read()
    files = ts_to_json(bracketed(f, f.index("parseByPattern(") + len("parseByPattern(")))
    g = open(os.path.join(src, "folderIcons.ts")).read()
    start = g.index("export const folderIcons")
    folders = next(t for t in ts_to_json(bracketed(g, g.index("[", g.index("=", start)))) if t["name"] == "specific")

    def usable(e):
        return not e.get("clone") and not e.get("enabledFor") and not e.get("disabled") and os.path.exists(os.path.join(icons_dir, e["name"] + ".svg"))

    files = [e for e in files if usable(e)]
    rank = {n: i for i, n in enumerate(popular)}
    files.sort(key=lambda e: rank.get(e["name"], len(popular)))  # stable: Material's order after

    types, names, globs, used = {}, {}, [], set()
    seen_globs = set()

    def rule(pattern, icon, kind=None):
        if pattern in seen_globs or len(globs) >= MAX_GLOBS:
            return
        seen_globs.add(pattern)
        globs.append({"glob": pattern, "icon": icon} | ({"kind": kind} if kind else {}))
        used.add(icon)

    # What VS Code tells by a language id swala hasn't: GitHub's workflows.
    for g in ("*.yml", "*.yaml"):
        rule(".github/workflows/" + g, "github-actions-workflow", "file")
    for e in files:
        for ext in e.get("fileExtensions", []):
            if ext.startswith("."):
                # A dotfile and its forms (`.ncurc.json`): swala's types start
                # after a name's first dot, so it's a whole name.
                key = ext.lower()
                if key not in names and len(names) < MAX_ENTRIES:
                    names[key] = e["name"]
                    used.add(e["name"])
                continue
            key = "." + ext.lower()
            if key not in types and len(types) < MAX_ENTRIES:
                types[key] = e["name"]
                used.add(e["name"])
        for n in e.get("fileNames", []) + expand(e.get("patterns", {})):
            key = n.lower()
            if "/" in key:
                rule(n, e["name"], "file")  # a path: a rule, matched at any depth
            elif key not in names and len(names) < MAX_ENTRIES:
                names[key] = e["name"]
                used.add(e["name"])
        for name, p in e.get("patterns", {}).items():
            if p.lower() == "cosmiconfig":  # `.config/<name>rc` and its forms
                rule(f".config/{name}rc", e["name"], "file")
                rule(f".config/{name}rc.*", e["name"], "file")
    folder_map, open_map = {}, {}
    # Material's forms of each folder name (folderGenerator.ts,
    # extendFolderNames), all names in one form before the next.
    for pre, post in FOLDER_FORMS:
        for e in folders["icons"]:
            if not usable(e):
                continue
            for n in e.get("folderNames", []):
                key = (pre + n + post).lower()
                if "/" in key:
                    rule(pre + n + post + "/", e["name"])
                elif key not in folder_map and len(folder_map) < MAX_ENTRIES:
                    folder_map[key] = e["name"]
                    open_map[key] = e["name"] + "-open"
                    used.add(e["name"])
    used |= {"document", "folder-base"}

    # Languages by swala's names (VS Code's ids, mostly the same).
    t = open(os.path.join(src, "languageIcons.ts")).read()
    langs = {}
    for e in ts_to_json(bracketed(t, t.index("[", t.index("=", t.index("languageIcons"))))):
        if not usable(e):
            continue
        for lang in e.get("ids", []):
            if lang not in langs and len(langs) < MAX_ENTRIES:
                langs[lang] = e["name"]
                used.add(e["name"])

    # Iconify's names are [a-z0-9-]: Material's `_` becomes `-`.
    names_out = {n: n.replace("_", "-") for n in used}
    if len(set(names_out.values())) != len(names_out):
        sys.exit("two icons share a name once `_` is `-`")
    rn = names_out.get
    types = {k: rn(v) for k, v in types.items() if k.isascii()}
    names = {k: rn(v) for k, v in names.items() if k.isascii()}
    folder_map = {k: rn(v) for k, v in folder_map.items() if k.isascii()}
    langs = {k: rn(v) for k, v in langs.items() if k.isascii()}
    for g in globs:
        g["icon"] = rn(g["icon"])
    open_map = {k: rn(v[: -len("-open")]) + "-open" for k, v in open_map.items() if k.isascii()}

    icons = {}
    light = {}
    for name in sorted(used):
        raw = open(os.path.join(icons_dir, name + ".svg")).read()
        body, w, h = drawable(raw)
        out = rn(name)
        add(icons, out, body, w, h)
        lit = os.path.join(icons_dir, name + "_light.svg")
        if os.path.exists(lit):
            body, w, h = drawable(open(lit).read())
            add(icons, out + "-light", body, w, h)
            light[out] = out + "-light"
        if name.startswith("folder-"):
            opened = open_folder(raw)
            if opened:
                body, w, h = drawable(opened)
                add(icons, out + "-open", body, w, h)
    open_map = {k: v for k, v in open_map.items() if v in icons}

    # Languages Material hasn't, with their projects' own icons (EXTRAS),
    # their colors as made.
    here = os.path.dirname(os.path.abspath(__file__))
    for name, extra in EXTRAS.items():
        body, w, h = drawable(open(os.path.join(here, "vivid-extras", name + ".svg")).read(), tinted=False)
        add(icons, name, body, w, h)
        if extra.get("light"):
            body, w, h = drawable(open(os.path.join(here, "vivid-extras", name + "-light.svg")).read(), tinted=False)
            add(icons, name + "-light", body, w, h)
            light[name] = name + "-light"
        for t in extra.get("types", []):
            types[t] = name
        for l in extra.get("languages", []):
            langs[l] = name
    folder_open = "folder-base-open" if "folder-base-open" in icons else ""

    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "plugins", "vivid-icons")
    os.makedirs(os.path.join(root, "icons"), exist_ok=True)
    set_path = os.path.join(root, "icons", PREFIX + ".json")
    set_text = json.dumps({"prefix": PREFIX, "info": {"name": "Vivid", "license": {"title": "MIT"}, "author": {"name": "Material Icon Theme for VS Code, by Material Extensions; tinted for swala", "url": "https://github.com/material-extensions/vscode-material-icon-theme"}}, "icons": icons}, separators=(",", ":"), sort_keys=True) + "\n"
    if len(set_text.encode()) > MAX_SET:
        sys.exit(f"{set_path} would be {len(set_text.encode())} bytes; swala reads at most {MAX_SET}")
    manifest_path = os.path.join(root, "plugin.json")
    manifest = json.load(open(manifest_path))
    manifest["contributes"]["icon_sets"] = [{
        "name": PREFIX, "title": "Vivid", "set": "icons/" + PREFIX + ".json",
        "files": {"globs": globs, "types": types, "names": names, "folders": folder_map, "folders_open": open_map,
                  "light": light, "languages": langs, "file": "document", "folder": "folder-base", "folder_open": folder_open},
    }]
    text = json.dumps(manifest, indent=2, ensure_ascii=False) + "\n"
    if len(text.encode()) > MAX_MANIFEST:
        sys.exit(f"plugin.json would be {len(text.encode())} bytes; swala reads at most {MAX_MANIFEST}")
    # Both written beside their places first, then renamed: a failure leaves
    # the old pair as it was, never a manifest naming icons the set lacks.
    for path, body in ((set_path, set_text), (manifest_path, text)):
        with open(path + ".new", "w") as out:
            out.write(body)
    os.replace(set_path + ".new", set_path)
    os.replace(manifest_path + ".new", manifest_path)
    print(f"{len(icons)} icons; {len(globs)} rules, {len(types)} types, {len(names)} names, {len(folder_map)} folders "
          f"({len(open_map)} open), {len(light)} light, {len(langs)} languages", file=sys.stderr)


# Material's open folder (src/scripts/svg/generateOpenFolderIcons.ts), in
# place of the closed folder's shape (the element `id="folder"`).
OPEN_FOLDER_PATH = ("M14.483 6H4.721a1 1 0 0 0-.949.684L2 12V5h12a1 1 0 0 0-1-1H7.562a1 1 0 0 1-.64-.232l-.644-.536A1 1 0 0 0 "
                    "5.638 3H2a1 1 0 0 0-1 1v8a1 1 0 0 0 1 1h11l2.403-5.606A1 1 0 0 0 14.483 6")


def add(icons, name, body, w, h):
    """A made variant, never over an icon of Material's own name."""
    if name in icons:
        sys.exit(f"{name}: made twice")
    icons[name] = {"body": body, "width": w, "height": h}


def open_folder(svg):
    """The open variant of a 16×16 folder icon; None when it isn't one."""
    if 'viewBox="0 0 16 16"' not in svg:
        return None
    m = re.search(r'<path\b[^>]*\bid="folder"[^>]*>', svg)
    if not m:
        return None
    tag = re.sub(r'\bd="[^"]*"', 'd="' + OPEN_FOLDER_PATH + '"', m.group(0))
    return svg[: m.start()] + tag + svg[m.end():]


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
