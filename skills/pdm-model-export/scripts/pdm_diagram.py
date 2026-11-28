#!/usr/bin/env python3
"""Render a PowerDesigner physical data model (.pdm) as one self-contained interactive HTML diagram.

The same viewer as erwin-model-export: tables and views with their columns, keys, references, and the
model's metadata (comments, logical names, business terms, packages and diagrams as subject areas,
extended attributes, lists of values, classification suggestions). Tables are placed where they are on
the model's main PowerDesigner diagram, spaced out so the boxes don't overlap; tables missing from it are
placed automatically.

Usage:
    pdm_diagram.py MODEL.pdm [--out FILE.html] [--title TITLE] [--layout LAYOUT.json|none|auto]
                   [--save-layout FILE.json] [--select TABLE]
"""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from collections import defaultdict

HERE = os.path.dirname(os.path.realpath(__file__))
sys.path.insert(0, HERE)
import erwin_diagram as viewer  # noqa: E402  (shared viewer: build_data, auto_layout, template)

A, C, O = '{attribute}', '{collection}', '{object}'


def export(model, tmp):
    meta, gloss = os.path.join(tmp, 'meta'), os.path.join(tmp, 'gloss')
    cmd = [sys.executable, '-I', os.path.join(HERE, 'pdm2sql.py'), model,
           '--out', os.path.join(tmp, 'model.sql'), '--metadata', meta, '--glossary', gloss]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        sys.exit(f'parser failed on {model}\n{res.stdout}{res.stderr}')
    with open(os.path.join(meta, 'model.json'), encoding='utf-8') as f:
        return json.load(f), gloss


def diagram_layout(path, data):
    """Positions from the PowerDesigner diagram that shows the most tables, scaled to the viewer's boxes."""
    root = ET.parse(path).getroot()
    model = root.find(f'{O}RootObject/{C}Children/{O}Model')
    code_of = {}
    for kind in ('Table', 'View'):
        for e in model.iter(O + kind):
            if e.get('Id'):
                code_of[e.get('Id')] = re.sub(r'[^0-9A-Za-z]+', '_', e.findtext(A + 'Code') or '').strip('_').lower()
    best = None
    for d in model.iter(O + 'PhysicalDiagram'):
        if not d.get('Id'):
            continue
        rects = {}
        for s in list(d.iter(O + 'TableSymbol')) + list(d.iter(O + 'ViewSymbol')):
            obj = s.find(f'{C}Object')
            ref = obj[0].get('Ref') if obj is not None and len(obj) else None
            m = re.match(r'\(\((-?\d+),\s*(-?\d+)\),\s*\((-?\d+),\s*(-?\d+)\)\)', s.findtext(A + 'Rect') or '')
            if ref in code_of and m:
                x0, y0, x1, y1 = map(int, m.groups())
                rects[code_of[ref]] = (min(x0, x1), max(y0, y1), abs(x1 - x0))
        if best is None or len(rects) > len(best):
            best = rects
    names = {t['name']: t for t in data['tables']} | {v['name']: v for v in data['views']}
    rects = {k: v for k, v in (best or {}).items() if k in names}
    if len(rects) < 2:
        return {}
    widths = sorted(r[2] for r in rects.values())
    scale = viewer.BOX_W / max(widths[len(widths) // 2], 1) * 1.3
    minx = min(r[0] for r in rects.values())
    maxy = max(r[1] for r in rects.values())
    pos = {k: [viewer.MARGIN + (r[0] - minx) * scale, viewer.MARGIN + (maxy - r[1]) * scale] for k, r in rects.items()}

    # PowerDesigner boxes and the viewer's differ in height: push overlapping boxes down
    def size(n):
        o = names[n]
        return viewer.height(o, n in {v['name'] for v in data['views']})
    placed = []
    for n in sorted(pos, key=lambda n: (pos[n][1], pos[n][0])):
        x, y = pos[n]
        moved = True
        while moved:
            moved = False
            for p in placed:
                px, py = pos[p]
                if abs(px - x) < viewer.BOX_W + 30 and y < py + size(p) + 30 and py < y + size(n) + 30:
                    y = py + size(p) + viewer.GAP
                    moved = True
        pos[n] = [round(x), round(y)]
        placed.append(n)
    # anything not on that diagram goes in a column on the right
    right = max(p[0] for p in pos.values()) + viewer.COL_STEP
    y = viewer.MARGIN
    for n in names:
        if n not in pos:
            pos[n] = [round(right), y]
            y += size(n) + viewer.GAP
    return pos


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    ap.add_argument('model', help='path to the .pdm file (XML)')
    ap.add_argument('--out', help='HTML file to write (default: <model>.diagram.html next to the model)')
    ap.add_argument('--title', help='page title (default: model file name)')
    ap.add_argument('--layout', help='JSON {name: [x, y]} positions; "auto" ignores the PowerDesigner diagram, "none" '
                                     'skips assets/layouts. Default: assets/layouts/<model file stem>.json when '
                                     'present, else the PowerDesigner diagram')
    ap.add_argument('--save-layout', help='also write the positions used, for hand-tuning')
    ap.add_argument('--select', help='table or view selected when the page opens')
    a = ap.parse_args()

    stem = os.path.splitext(os.path.basename(a.model))[0]
    title = a.title or stem
    with tempfile.TemporaryDirectory() as tmp:
        m, gloss = export(a.model, tmp)
        skipped = [v['name'] for v in m['views'] if not v.get('created')]
        m['views'] = [v for v in m['views'] if v.get('created')]   # only views the SQL creates
        data = viewer.build_data(m, gloss, title)
    if skipped:
        print(f'not shown (not created by the SQL): views {", ".join(skipped)}', file=sys.stderr)

    pos = viewer.auto_layout(data)
    source = 'automatic'
    if a.layout != 'auto':
        from_pd = diagram_layout(a.model, data)
        if from_pd:
            pos, source = from_pd, 'PowerDesigner diagram'
    layout_file = a.layout if a.layout not in (None, 'none', 'auto') else \
        os.path.join(os.path.dirname(HERE), 'assets', 'layouts', re.sub(r'\W+', '_', stem.lower()) + '.json')
    if a.layout != 'none' and os.path.exists(layout_file):
        with open(layout_file, encoding='utf-8') as f:
            given = json.load(f)
        pos.update({k: v for k, v in given.items() if k in pos})
        source = layout_file
    data['layout'] = pos
    if a.save_layout:
        with open(a.save_layout, 'w', encoding='utf-8') as f:
            json.dump(pos, f, indent=1)

    if a.select and a.select in pos:
        data['default_selected'] = a.select
    else:
        deg = defaultdict(int)
        for r in data['rels']:
            deg[r['parent']] += 1
            deg[r['child']] += 1
        data['default_selected'] = max(deg, key=lambda n: deg[n]) if deg else (data['tables'] or data['views'])[0]['name']

    with open(viewer.TEMPLATE, encoding='utf-8') as f:
        html = f.read()
    html = html.replace('not part of the erwin model', 'not part of the PowerDesigner model')
    html = html.replace("from the model's user-defined properties", "from the model's extended attributes and owners")
    blob = json.dumps(data, ensure_ascii=False).replace('</', '<\\/')
    html = html.replace('__TITLE__', title.replace('<', '&lt;')).replace('__DATA__', blob)
    out = a.out or os.path.join(os.path.dirname(os.path.abspath(a.model)), stem + '.diagram.html')
    with open(out, 'w', encoding='utf-8') as f:
        f.write(html)
    n_cols = sum(len(t['cols']) for t in data['tables'])
    print(f"{data['model']}: {len(data['tables'])} tables ({n_cols} columns), {len(data['rels'])} relationships, "
          f"{len(data['views'])} views, {len(data['subject_areas'])} subject areas, layout: {source} -> {out}")


if __name__ == '__main__':
    main()
