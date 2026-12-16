#!/usr/bin/env python3
"""A VS Code color theme (JSON with comments, `include`s followed) to a swala
theme file: `ui` from its workbench colors, `syntax` from its tokenColors by
TextMate scope, every pair zui's contrast audit checks (z-ui
docs/theme-pairs.json) raised where it falls short, each change reported.

usage: tools/import-vscode-theme.py PAIRS_JSON THEME_JSON OUT_JSON TITLE AUTHOR
"""
import json, os, re, sys

# --- JSON with comments ----------------------------------------------------

def jsonc(text):
    out, i, n, s = [], 0, len(text), False
    while i < n:
        c = text[i]
        if s:
            out.append(c)
            if c == '\\': out.append(text[i + 1]); i += 2; continue
            if c == '"': s = False
            i += 1; continue
        if c == '"': s = True; out.append(c); i += 1; continue
        if text.startswith('//', i):
            j = text.find('\n', i); i = n if j < 0 else j; continue
        if text.startswith('/*', i):
            j = text.find('*/', i + 2); i = n if j < 0 else j + 2; continue
        out.append(c); i += 1
    t = ''.join(out)
    t = re.sub(r',(\s*[}\]])', r'\1', t)
    return json.loads(t)

def load(path):
    d = jsonc(open(path, encoding='utf-8-sig').read())
    if 'include' in d:
        base = load(os.path.join(os.path.dirname(path), d['include']))
        colors = dict(base.get('colors', {})); colors.update(d.get('colors', {}))
        d['colors'] = colors
        d['tokenColors'] = base.get('tokenColors', []) + d.get('tokenColors', [])
        d.setdefault('type', base.get('type'))
    return d

# --- color -----------------------------------------------------------------

def parse(c):
    c = c.strip().lstrip('#')
    if len(c) in (3, 4): c = ''.join(ch * 2 for ch in c)
    if len(c) == 6: c += 'ff'
    if len(c) != 8: raise ValueError(c)
    return tuple(int(c[k:k + 2], 16) for k in (0, 2, 4, 6))

def hexs(c): return '#%02x%02x%02x' % c[:3]

def lin(v):
    v /= 255
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4

def unlin(v):
    v = 12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055
    return max(0, min(255, round(v * 255)))

def over(fg, bg):
    """fg mixed over the opaque bg by its alpha, in linear light."""
    a = fg[3] / 255
    return tuple(unlin(lin(f) * a + lin(b) * (1 - a)) for f, b in zip(fg[:3], bg[:3])) + (255,)

def lum(c): return 0.2126 * lin(c[0]) + 0.7152 * lin(c[1]) + 0.0722 * lin(c[2])

def contrast(fg, bg):
    """zui's mixedContrast: luminances mixed by fg's alpha."""
    a = fg[3] / 255
    b = lum(bg); f = a * lum(fg) + (1 - a) * b
    return (max(f, b) + 0.05) / (min(f, b) + 0.05)

def mix(a, b, t): return tuple(round(x + (y - x) * t) for x, y in zip(a[:3], b[:3])) + (255,)

# --- TextMate scope matching -------------------------------------------------

def rules(tc):
    out = []
    for r in tc:
        s = r.get('settings', {})
        sc = r.get('scope')
        if sc is None: continue
        scopes = sc if isinstance(sc, list) else [x for x in sc.split(',')]
        for x in scopes:
            x = x.strip()
            if not x or ' ' in x or '-' in x.split('.')[0]: continue  # contextual, exclusions
            out.append((x, s))
    return out

def style_for(rs, scope):
    """The settings of the most specific selector that is a prefix of
    `scope` (later wins on a tie), foreground and fontStyle each from the
    best rule that sets it, as VS Code merges them."""
    best = {}
    for k in ('foreground', 'fontStyle'):
        score, val = -1, None
        for i, (sel, s) in enumerate(rs):
            if k not in s: continue
            if scope == sel or scope.startswith(sel + '.'):
                sc = sel.count('.') + 1
                if sc >= score: score, val = sc, s[k]
        if val is not None: best[k] = (val, score)
    return best

def first(rs, scopes):
    """The best-matching rule's style over all `scopes`: the most specific
    selector wins, an earlier scope on a tie."""
    best, score = {}, 0
    for sc in scopes:
        st = style_for(rs, sc)
        if 'foreground' in st and st['foreground'][1] > score:
            best, score = st, st['foreground'][1]
    return best

SEMANTIC = {'property': 'property', 'function': 'function', 'type': 'type', 'namespace': 'namespace',
            'macro': 'macro', 'variable': 'variable', 'variable.parameter': 'parameter',
            'function.method': 'method', 'constant.builtin': 'enumMember'}

def semantic(d, role):
    k = SEMANTIC.get(role)
    v = d.get('semanticTokenColors', {}).get(k) if k else None
    if isinstance(v, str): return {'foreground': (v, 1)}
    if isinstance(v, dict) and 'foreground' in v:
        o = {'foreground': (v['foreground'], 1)}
        if v.get('italic'): o['fontStyle'] = ('italic', 1)
        if v.get('bold'): o['fontStyle'] = ('bold', 1)
        return o
    return None

ROLES = {
    'keyword': ['keyword', 'keyword.control', 'storage'],
    'function': ['entity.name.function', 'support.function'],
    'type': ['entity.name.type', 'support.type', 'support.class', 'entity.name.class'],
    'variable': ['variable', 'variable.other', 'variable.other.readwrite'],
    'constant': ['constant.language', 'variable.other.constant', 'constant'],
    'string': ['string', 'string.quoted'],
    'number': ['constant.numeric'],
    'comment': ['comment', 'punctuation.definition.comment'],
    'operator': ['keyword.operator'],
    'punctuation': ['punctuation', 'punctuation.separator', 'meta.brace'],
    'property': ['variable.other.property', 'variable.other.object.property', 'support.type.property-name', 'meta.object-literal.key'],
    'tag': ['entity.name.tag'],
    'attribute': ['entity.other.attribute-name'],
    'namespace': ['entity.name.namespace', 'entity.name.type.namespace', 'entity.name.type.module', 'entity.name.type'],
    'macro': ['entity.name.function.preprocessor', 'entity.name.function.macro', 'meta.preprocessor', 'keyword.control.directive'],
    'escape': ['constant.character.escape'],
    'label': ['entity.name.label', 'entity.name.goto-label'],
    'error': ['invalid', 'invalid.illegal'],
    'heading': ['markup.heading', 'entity.name.section.markdown', 'markup.heading.markdown'],
    'emphasis': ['markup.italic'],
    'strong': ['markup.bold'],
    'link': ['markup.underline.link', 'string.other.link', 'markup.link'],
    'literal': ['markup.inline.raw', 'markup.raw', 'markup.fenced_code.block'],
}

# Capture names past the roles, given only where the theme colors them
# apart from the role they'd fall back to.
EXTRA = {
    'keyword.control': ['keyword.control'],
    'keyword.import': ['keyword.control.import', 'keyword.control.export'],
    'keyword.storage': ['storage.type', 'storage.modifier'],
    'function.builtin': ['support.function'],
    'function.method': ['entity.name.function.member', 'meta.function-call.method'],
    'variable.builtin': ['variable.language'],
    'variable.parameter': ['variable.parameter'],
    'type.builtin': ['support.type.primitive', 'support.type.builtin', 'storage.type.primitive'],
    'constant.builtin': ['constant.language'],
    'string.regexp': ['string.regexp'],
    'string.special': ['string.regexp', 'constant.other.symbol'],
    'comment.documentation': ['comment.block.documentation'],
    'punctuation.bracket': ['punctuation.bracket', 'meta.brace'],
    'markup.list': ['markup.list', 'punctuation.definition.list.begin.markdown'],
    'markup.quote': ['markup.quote'],
}

UI = {
    'background': ['editor.background'],
    'surface': ['sideBar.background', 'editorGroupHeader.tabsBackground', 'panel.background', 'editor.background'],
    'text': ['editor.foreground', 'foreground'],
    'text_muted': ['descriptionForeground', 'tab.inactiveForeground', 'editorLineNumber.foreground'],
    'accent': ['textLink.foreground', 'focusBorder', 'button.background'],
    'caret': ['editorCursor.foreground'],
    'selection': ['editor.selectionBackground'],
    'selection_unfocused': ['editor.inactiveSelectionBackground', 'editor.selectionHighlightBackground'],
    'border': ['panel.border', 'sideBar.border', 'editorGroup.border', 'contrastBorder'],
    'control': ['input.background', 'dropdown.background'],
    'control_hover': ['list.hoverBackground', 'button.secondaryHoverBackground', 'toolbar.hoverBackground'],
    'on_accent': ['button.foreground'],
    'scrollbar': ['scrollbarSlider.background'],
    'scrollbar_hot': ['scrollbarSlider.hoverBackground', 'scrollbarSlider.activeBackground'],
    'invalid': ['editorError.foreground', 'errorForeground'],
    'warning': ['editorWarning.foreground', 'list.warningForeground'],
}

def main():
    pairs_path, src, out_path, title, author = sys.argv[1:6]
    pj = json.load(open(pairs_path))
    for c in pj['checks']:  # the math agrees with zui's
        got = contrast(parse(c['fg']), parse(c['bg']))
        assert abs(got - c['ratio']) < 0.01, (c, got)
    d = load(src)
    dark = d.get('type', 'dark') in ('dark', 'hc', 'hc-black')
    cols = d.get('colors', {})
    rs = rules(d.get('tokenColors', []))
    notes = []

    def ui(name, fallback):
        for k in UI[name]:
            v = cols.get(k)
            if isinstance(v, str) and v.startswith('#'):
                if name == 'text_muted' and parse(v)[:3] == parse(cols.get('editor.foreground', cols.get('foreground', '#000')))[:3]: continue
                return parse(v), k
        return fallback, None

    bg, _ = ui('background', parse('#1e1e1e' if dark else '#ffffff'))
    bg = bg[:3] + (255,)
    dark = lum(bg) < 0.18  # the background decides, whatever `type` says (some files leave it out)
    text, _ = ui('text', parse('#d4d4d4' if dark else '#333333'))
    text = over(text, bg)
    u = {'background': bg, 'text': text}
    for name in UI:
        if name in u: continue
        c, k = ui(name, None)
        if c is None:
            c = {'surface': bg, 'text_muted': mix(text, bg, 0.3), 'accent': text,
                 'caret': text, 'selection': mix(bg, text, 0.25), 'selection_unfocused': mix(bg, text, 0.12),
                 'border': mix(bg, text, 0.35), 'control': bg, 'control_hover': mix(bg, text, 0.08),
                 'on_accent': bg, 'scrollbar': mix(bg, text, 0.4), 'scrollbar_hot': mix(bg, text, 0.55),
                 'invalid': parse('#f14c4c' if dark else '#e51400'), 'warning': parse('#cca700' if dark else '#bf8803')}[name]
            notes.append(f'ui.{name}: not in the theme; derived')
        u[name] = over(c, bg) if c[3] != 255 else c
    syn = {}
    fallback = {'error': 'invalid', 'literal': 'string', 'link': 'accent', 'heading': 'keyword'}
    for role, scopes in ROLES.items():
        st = first(rs, scopes)
        if 'foreground' not in st or st['foreground'][1] <= 1:
            st = semantic(d, role) or st
        if 'foreground' not in st:
            fb = fallback.get(role)
            if fb in syn: st = {'foreground': (hexs(syn[fb]['color']), 0)}
            elif fb in u: st = {'foreground': (hexs(u[fb]), 0)}
            if fb: notes.append(f'syntax.{role}: not in the theme; as {fb}')
        fg = parse(st['foreground'][0]) if 'foreground' in st else text
        fs = st.get('fontStyle', ('', 0))[0] or ''
        e = {'color': over(fg, bg)}
        if 'bold' in fs or role in ('heading', 'strong'): e['bold'] = True
        if 'italic' in fs or role == 'emphasis': e['italic'] = True
        syn[role] = e
    extra = {}
    for cap, scopes in EXTRA.items():
        st = first(rs, scopes)
        if 'foreground' not in st or st['foreground'][1] <= 1:
            st = semantic(d, cap) or st
        if 'foreground' not in st: continue
        parent = cap.split('.')[0]
        c = over(parse(st['foreground'][0]), bg)
        fs = st.get('fontStyle', ('', 0))[0] or ''
        e = {'color': c}
        if 'bold' in fs: e['bold'] = True
        if 'italic' in fs: e['italic'] = True
        p = syn.get(parent, {})
        if e.get('color') != p.get('color') or e.get('italic', False) != p.get('italic', False) or e.get('bold', False) != p.get('bold', False):
            extra[cap] = e

    # --- contrast: zui's pairs, raised where short ---------------------------
    to = parse('#ffffff') if dark else parse('#000000')
    away = parse('#000000') if dark else parse('#ffffff')

    def fix_fg(get, put, label, bgs, mn):
        mn += 0.02  # zui computes in f32 from its own sRGB table: a margin, so the edge doesn't round under
        c = get()
        worst = min(contrast(c, b) for b in bgs)
        if worst >= mn: return
        for k in range(1, 129):
            m = mix(c, to, k / 128)
            if min(contrast(m, b) for b in bgs) >= mn:
                put(m); notes.append(f'{label}: {hexs(c)} raised to {hexs(m)} ({worst:.2f}:1 to {mn}:1)'); return
        put(to); notes.append(f'{label}: {hexs(c)} raised to {hexs(to)}')

    def fix_bg(name, fgs, mn):
        mn += 0.02
        c = u[name]
        worst = min(contrast(f, c) for f in fgs)
        if worst >= mn: return
        for k in range(1, 129):
            m = mix(c, bg, k / 128)
            if min(contrast(f, m) for f in fgs) >= mn:
                u[name] = m; notes.append(f'ui.{name}: {hexs(c)} toward the background, {hexs(m)} ({worst:.2f}:1 to {mn}:1)'); return
        u[name] = bg; notes.append(f'ui.{name}: {hexs(c)} set to the background')

    def byrole(fg, bgname):
        return [p['min'] for p in pj['pairs'] if p['fg'] == fg and p['bg'] == bgname]

    # Backgrounds the text sits on come first: selections and hovers give
    # way to the text, not the text to them.
    for b in ('selection', 'selection_unfocused', 'control', 'control_hover', 'surface'):
        fgs = [u['text']]
        if b in ('selection_unfocused', 'control', 'surface'): fgs.append(u['text_muted'])
        fix_bg(b, [u['text']], 4.5)
    groups = {}
    for p in pj['pairs']:
        if p['fg'].startswith('syntax.'): continue
        groups.setdefault(p['fg'], []).append((p['bg'], p['min']))
    for fg in ('text', 'text_muted', 'invalid', 'warning', 'caret', 'border', 'scrollbar', 'scrollbar_hot', 'accent'):
        for mn in sorted({m for _, m in groups.get(fg, [])}):
            bgs = [u[b] for b, m in groups[fg] if m == mn and b in u and b != 'on_accent']
            if bgs: fix_fg(lambda: u[fg], lambda v: u.__setitem__(fg, v), f'ui.{fg}', bgs, mn)
    if contrast(u['on_accent'], u['accent']) < 4.5:
        old = u['on_accent']
        w, b = parse('#ffffff'), parse('#000000')
        u['on_accent'] = w if contrast(w, u['accent']) >= contrast(b, u['accent']) else b
        notes.append(f'ui.on_accent: {hexs(old)} to {hexs(u["on_accent"])} on the accent')
        if contrast(u['on_accent'], u['accent']) < 4.5:
            notes.append('ui.on_accent: still under 4.5:1 on the accent')
    for role in syn:
        fix_fg(lambda: syn[role]['color'], lambda v: syn[role].__setitem__('color', v), f'syntax.{role}', [bg], 4.5)
    for cap in extra:
        fix_fg(lambda: extra[cap]['color'], lambda v: extra[cap].__setitem__('color', v), f'syntax.{cap}', [bg], 4.5)

    # --- check it all, as zui's audit will ------------------------------------
    for p in pj['pairs']:
        f = syn[p['fg'][7:]]['color'] if p['fg'].startswith('syntax.') else u[p['fg']]
        r = contrast(f, u[p['bg']])
        if r < p['min'] - 1e-6:
            notes.append(f'STILL SHORT: {p["fg"]} on {p["bg"]} {r:.2f}:1 < {p["min"]}')

    def st(e):
        if set(e) == {'color'}: return hexs(e['color'])
        o = {'color': hexs(e['color'])}
        for k in ('bold', 'italic'):
            if e.get(k): o[k] = True
        return o
    syntax = {k: st(v) for k, v in syn.items()}
    for k, v in extra.items(): syntax[k] = st(v)
    for role in ('heading', 'strong', 'emphasis'):  # explicit, not inherited by accident
        if isinstance(syntax[role], str): syntax[role] = {'color': syntax[role]}
        syntax[role].setdefault('bold', role != 'emphasis' or None)
        syntax[role] = {k: v for k, v in syntax[role].items() if v is not None}
    if 'emphasis' in syntax: syntax['emphasis']['italic'] = True
    outd = {
        'title': title,
        'author': author,
        'inherits': 'dark' if dark else 'light',
        'variant': 'dark' if dark else 'light',
        'ui': {k: hexs(u[k]) for k in UI},
        'syntax': syntax,
    }
    with open(out_path, 'w') as f:
        json.dump(outd, f, indent=2, ensure_ascii=False); f.write('\n')
    for n in notes: print(f'{os.path.basename(out_path)}: {n}')

main()
