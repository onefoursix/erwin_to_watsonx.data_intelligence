#!/usr/bin/env python3
"""Export SQL (tables, keys, comments and views) and governance metadata from a PowerDesigner physical
data model (.pdm), without PowerDesigner.

Reads the XML form of the .pdm file (PowerDesigner's default; binary .pdm files must be re-saved as XML
from PowerDesigner: File > Save As > "Physical Data Model (XML)"). It builds the same model and glossary
structures as erwin2postgres.py and reuses its SQL writers, so the output matches the erwin exports:

  - one table per PDM table, with primary keys, alternate (unique) keys, NOT NULL for mandatory columns,
    foreign keys from the PDM references, and the comments as table and column descriptions
  - one view per PDM view, from the view's own SQL query, with table and column names checked against the
    model and qualified with the schema. PowerDesigner stores the query as written for the model's target
    database, so it is translated lightly per dialect; a view that names tables or columns the model doesn't
    have is written as a comment only. Views are created after the tables' transaction, each on its own, so
    a view the database rejects doesn't stop the rest.

With --glossary DIR it also writes the governance files in erwin2postgres.py's formats: glossary.csv
(categories from the PDM packages and diagrams, business terms from the table and column names and
comments), term_assignments.csv, reference_data/*.csv (lists of values), custom_properties.csv (extended
attributes and owners) and classification_suggestions.csv.

Usage: pdm2sql.py MODEL.pdm [--schema NAME] [--out FILE] [--dialect D] [--metadata DIR] [--glossary DIR [--category NAME]]
"""
import argparse
import os
import re
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import erwin2postgres as e2p  # noqa: E402
from erwin2postgres import snake, unique, pg_type, qi, ql, PG_MAX_IDENT  # noqa: E402

A, C, O = '{attribute}', '{collection}', '{object}'
SEP = ' >> '
BOOL_TYPES = re.compile(r'^(bool|boolean|bit)$', re.I)
SQL_WORDS = {'select', 'from', 'where', 'and', 'or', 'not', 'null', 'is', 'as', 'on', 'in', 'like', 'between',
             'group', 'order', 'by', 'having', 'union', 'all', 'distinct', 'case', 'when', 'then', 'else', 'end',
             'join', 'inner', 'left', 'right', 'full', 'outer', 'cross', 'natural', 'asc', 'desc', 'limit',
             'true', 'false', 'exists', 'any', 'some', 'intersect', 'except', 'minus', 'with', 'using', 'top',
             'cast', 'convert', 'interval', 'escape', 'offset', 'fetch'}
FROM_END = {'where', 'group', 'order', 'having', 'union', 'limit', 'intersect', 'except', 'minus', 'window',
            'offset', 'fetch', 'for'}
JOIN_WORDS = {'join', 'inner', 'left', 'right', 'full', 'outer', 'cross', 'natural', 'straight_join'}
# function renames per dialect (MySQL/Sybase spellings PowerDesigner models often use)
FUNCS = {
    'postgres': {'ucase': 'upper', 'lcase': 'lower', 'ifnull': 'coalesce', 'isnull': 'coalesce', 'getdate': 'now'},
    'sqlserver': {'ucase': 'upper', 'lcase': 'lower', 'ifnull': 'coalesce', 'now': 'getdate'},
    'databricks': {'ucase': 'upper', 'lcase': 'lower', 'isnull': 'coalesce', 'getdate': 'now'},
}


def text(e, name):
    if e is None:
        return ''
    v = e.find(A + name)
    return (v.text or '').strip() if v is not None and v.text else ''


def rtf_to_text(s):
    """PowerDesigner stores Description/Annotation as RTF; keep the plain text."""
    if not s or not s.lstrip().startswith('{\\rtf'):
        return (s or '').strip()
    s = re.sub(r'\\\'([0-9a-fA-F]{2})', lambda m: bytes([int(m.group(1), 16)]).decode('cp1252', 'replace'), s)
    s = re.sub(r'\\u(-?\d+)\??', lambda m: chr(int(m.group(1)) % 65536), s)
    # drop destination groups ({\fonttbl ...}, {\colortbl ...}, {\*\generator ...})
    for _ in range(5):
        s = re.sub(r'\{\\(\*|fonttbl|colortbl|stylesheet|info|listtable|listoverridetable|generator)[^{}]*\}', '', s)
    s = re.sub(r'\\(par|line)\b ?', '\n', s)
    s = re.sub(r'\\tab\b ?', '\t', s)
    s = re.sub(r'\\[a-zA-Z]+-?\d* ?', '', s)
    s = s.replace('\\{', '{').replace('\\}', '}').replace('\\\\', '\\')
    s = re.sub(r'[{}]', '', s)
    return re.sub(r'\n\s*\n+', '\n', s).strip()


def extended_attributes(raw):
    """Parse ExtendedAttributesText: {ext-guid},ExtName,LEN={attr-guid},AttrName,LEN=value... (lengths in chars)."""
    out, i = [], 0
    while i < len(raw):
        m = re.compile(r'\s*\{[0-9A-Fa-f-]+\},([^,]*),(\d+)=').match(raw, i)
        if not m:
            break
        ext, body_len = m.group(1), int(m.group(2))
        body, i = raw[m.end():m.end() + body_len], m.end() + body_len
        j = 0
        while j < len(body):
            n = re.compile(r'\s*\{[0-9A-Fa-f-]+\},([^,]*),(\d+)=').match(body, j)
            if not n:
                break
            vlen = int(n.group(2))
            out.append((ext, n.group(1), body[n.end():n.end() + vlen]))
            j = n.end() + vlen
    return out


def lov(raw):
    """ListOfValues: one 'code<TAB>label' per line."""
    vals = []
    for line in (raw or '').replace('\r', '').split('\n'):
        if line.strip():
            code, _, label = line.partition('\t')
            vals.append((code.strip(), label.strip()))
    return vals


class PdmModel:
    def __init__(self, path):
        try:
            self.root = ET.parse(path).getroot()
        except ET.ParseError as ex:
            with open(path, 'rb') as f:
                head = f.read(64)
            hint = (' This looks like a binary .pdm: re-save it from PowerDesigner as "Physical Data Model (XML)".'
                    if b'<?xml' not in head else '')
            sys.exit(f'{path} is not a readable PowerDesigner XML model ({ex}).{hint}')
        self.model = self.root.find(f'{O}RootObject/{C}Children/{O}Model')
        if self.model is None:
            sys.exit(f'{path}: no <o:Model> inside; is this a PowerDesigner model file?')
        pi = re.search(r'<\?PowerDesigner ([^?]*)\?>', open(path, encoding='utf-8', errors='replace').read(4000))
        self.info = dict(re.findall(r'(\w+)="([^"]*)"', pi.group(1))) if pi else {}
        self.byid = {e.get('Id'): e for e in self.root.iter() if e.get('Id')}
        self.name = text(self.model, 'Name') or os.path.splitext(os.path.basename(path))[0]
        self.notes = []

    def ref(self, e, coll, kind=None):
        """Objects a collection points at (<c:coll><o:Kind Ref="oN"/></c:coll>)."""
        c = e.find(C + coll) if e is not None else None
        out = []
        for x in (list(c) if c is not None else []):
            if (kind is None or x.tag == O + kind) and x.get('Ref') in self.byid:
                out.append(self.byid[x.get('Ref')])
        return out

    def defined(self, tag):
        """Objects of a kind defined in this model (not shortcuts to other models)."""
        return [e for e in self.model.iter(O + tag) if e.get('Id')]

    def definition(self, e):
        return text(e, 'Comment') or rtf_to_text(text(e, 'Description')) or rtf_to_text(text(e, 'Annotation'))

    # ---------- tables, keys, references, domains ----------

    def build(self):
        tables, entities = set(), []
        self.col_of = {}          # PDM column id -> (table, column)
        self.col_obj = {}         # PDM column id -> column dict
        self.ent_of_table = {}    # PDM table id -> entity dict
        self.domains = {}
        for d in self.defined('PhysicalDomain'):
            self.domains[d.get('Id')] = {'id': d.get('Id'), 'name': text(d, 'Name') or text(d, 'Code'),
                                         'code': text(d, 'Code'), 'parent_id': None,
                                         'datatype': text(d, 'DataType'), 'definition': self.definition(d),
                                         'values': lov(text(d, 'ListOfValues'))}
        for t in self.defined('Table'):
            if text(t, 'Stereotype').lower() == 'external':
                continue
            code = text(t, 'Code') or text(t, 'Name') or f'table_{t.get("Id")}'
            tname = unique(snake(code)[:PG_MAX_IDENT], tables)
            tables.add(tname)
            pk = self.ref(t, 'PrimaryKey', 'Key')
            pk_id = pk[0].get('Id') if pk else None
            cols, taken = [], set()
            key_cols = set()
            for k in t.iterfind(f'{C}Keys/{O}Key'):
                if k.get('Id') == pk_id:
                    key_cols |= {c.get('Id') for c in self.ref(k, 'Key.Columns', 'Column')}
            for c in t.iterfind(f'{C}Columns/{O}Column'):
                ccode = text(c, 'Code') or text(c, 'Name') or f'column_{c.get("Id")}'
                col = unique(snake(ccode)[:PG_MAX_IDENT], taken)
                taken.add(col)
                dom = self.ref(c, 'Domain', 'PhysicalDomain')
                dom = self.domains.get(dom[0].get('Id')) if dom else None
                datatype = text(c, 'DataType') or (dom or {}).get('datatype', '')
                cd = {'id': c.get('Id'), 'attribute': text(c, 'Name') or ccode, 'column': col, 'code': ccode,
                      'datatype': datatype, 'primary_key': c.get('Id') in key_cols,
                      'foreign_key': False, 'mandatory': text(c, 'Column.Mandatory') == '1' or c.get('Id') in key_cols,
                      'definition': self.definition(c) or (dom or {}).get('definition', ''),
                      'domain': (dom or {}).get('name', ''), 'default': text(c, 'DefaultValue'),
                      'identity': text(c, 'Identity') == '1'}
                cd['pg_type'] = pg_type(datatype)
                cd['_values'] = lov(text(c, 'ListOfValues'))
                cd['_domain_values'] = (dom or {}).get('values', [])
                cd['_domain'] = (dom or {}).get('name')
                cd['_ext'] = extended_attributes(text(c, 'ExtendedAttributesText'))
                cols.append(cd)
                self.col_of[c.get('Id')] = (tname, col)
                self.col_obj[c.get('Id')] = cd
            keys, ak = [], 0
            for k in t.iterfind(f'{C}Keys/{O}Key'):
                kcols = [self.col_of[c.get('Id')][1] for c in self.ref(k, 'Key.Columns', 'Column') if c.get('Id') in self.col_of]
                if k.get('Id') == pk_id:
                    ktype = 'PK'
                else:
                    ak += 1
                    ktype = f'AK{ak}'
                keys.append({'type': ktype, 'name': text(k, 'Code') or text(k, 'Name'), 'columns': kcols,
                             'id': k.get('Id')})
            ie = 0
            for ix in t.iterfind(f'{C}Indexes/{O}Index'):
                icols = []
                for ic in ix.iterfind(f'{C}IndexColumns/{O}IndexColumn'):
                    icols += [self.col_of[c.get('Id')][1] for c in self.ref(ic, 'Column', 'Column') if c.get('Id') in self.col_of]
                if text(ix, 'Unique') == '1' and icols and not any(sorted(icols) == sorted(k['columns']) for k in keys):
                    ak += 1
                    keys.append({'type': f'AK{ak}', 'name': text(ix, 'Code'), 'columns': icols, 'id': ix.get('Id')})
                elif icols:
                    ie += 1
                    keys.append({'type': f'IE{ie}', 'name': text(ix, 'Code'), 'columns': icols, 'id': ix.get('Id')})
            owner = self.ref(t, 'Owner', 'User')
            ent = {'id': t.get('Id'), 'entity': text(t, 'Name') or code, 'table': tname, 'code': code,
                   'definition': self.definition(t), 'object_id': text(t, 'ObjectID'),
                   'owner': text(owner[0], 'Code') if owner else '', 'columns': cols, 'keys': keys,
                   '_ext': extended_attributes(text(t, 'ExtendedAttributesText'))}
            entities.append(ent)
            self.ent_of_table[t.get('Id')] = ent

        rels = []
        self.parent_col = {}   # child column id -> parent column id
        for r in self.defined('Reference'):
            parent = self.ref(r, 'ParentTable', 'Table')
            child = self.ref(r, 'ChildTable', 'Table')
            parent = self.ent_of_table.get(parent[0].get('Id')) if parent else None
            child = self.ent_of_table.get(child[0].get('Id')) if child else None
            if not parent or not child:
                continue
            pairs = []
            for j in r.iterfind(f'{C}Joins/{O}ReferenceJoin'):
                pc = self.ref(j, 'Object1', 'Column')
                cc = self.ref(j, 'Object2', 'Column')
                if pc and cc and pc[0].get('Id') in self.col_of and cc[0].get('Id') in self.col_of:
                    pairs.append((self.col_of[cc[0].get('Id')][1], self.col_of[pc[0].get('Id')][1]))
                    self.parent_col[cc[0].get('Id')] = pc[0].get('Id')
                    self.col_obj[cc[0].get('Id')]['foreign_key'] = True
            rels.append({'id': r.get('Id'), 'name': text(r, 'Name') or text(r, 'Code'), 'code': text(r, 'Code'),
                         'parent': parent['table'], 'child': child['table'],
                         'phrase': text(r, 'ParentRole'), 'inverse_phrase': text(r, 'ChildRole'),
                         'definition': self.definition(r), 'cardinality': text(r, 'Cardinality'),
                         'child_columns': [p[0] for p in pairs], 'parent_columns': [p[1] for p in pairs]})
        self.entities = entities
        views = self.build_views(entities)
        rules = self.business_rules()
        public = lambda d: {k: v for k, v in d.items() if not k.startswith('_')}
        return {'model': self.name, 'origin': 'PowerDesigner model', 'generator': 'pdm2sql.py',
                'target_dbms': self.info.get('Target', ''), 'powerdesigner_version': self.info.get('version', ''),
                'entities': [dict(public(e), columns=[public(c) for c in e['columns']]) for e in entities],
                'relationships': rels,
                'domains': [{k: d[k] for k in ('id', 'name', 'parent_id', 'datatype', 'definition', 'values')}
                            for d in self.domains.values()],
                'views': views, 'business_rules': rules}

    def business_rules(self):
        attached = {}
        for e in self.model.iter():
            if e.get('Id') and e.tag in (O + 'Table', O + 'Column', O + 'Reference', O + 'View'):
                for r in self.ref(e, 'AttachedRules', 'BusinessRule'):
                    where = (self.ent_of_table[e.get('Id')]['table'] if e.get('Id') in self.ent_of_table
                             else '.'.join(self.col_of[e.get('Id')]) if e.get('Id') in self.col_of
                             else text(e, 'Code'))
                    attached.setdefault(r.get('Id'), []).append(where)
        kinds = {'0': 'definition', '1': 'fact', '2': 'formula', '3': 'validation', '4': 'constraint'}
        return [{'name': text(r, 'Name'), 'code': text(r, 'Code'), 'type': kinds.get(text(r, 'Type'), text(r, 'Type')),
                 'definition': self.definition(r), 'server_expression': text(r, 'ServerExpression'),
                 'client_expression': text(r, 'ClientExpression'), 'attached_to': attached.get(r.get('Id'), [])}
                for r in self.defined('BusinessRule')]

    # ---------- views ----------

    def build_views(self, entities):
        by_code = {}
        for e in entities:
            by_code.setdefault(e['code'].lower(), e)
            by_code.setdefault(e['table'], e)
        vdefs = self.defined('View')
        names = {e['table'] for e in entities}
        vcode = {}
        for v in vdefs:
            code = text(v, 'Code') or text(v, 'Name') or f'view_{v.get("Id")}'
            vname = unique(snake(code)[:PG_MAX_IDENT], names)
            names.add(vname)
            vcode[code.lower()] = vname
            vcode[vname] = vname
        views = []
        for v in vdefs:
            code = text(v, 'Code') or text(v, 'Name') or f'view_{v.get("Id")}'
            query = text(v, 'View.SQLQuery') or text(v, 'SQLQuery')
            vw = {'id': v.get('Id'), 'view': text(v, 'Name') or code, 'name': vcode[code.lower()],
                  'definition': self.definition(v), 'user_sql': query, 'sources': [], 'joins': [],
                  'columns': [], 'notes': [], 'query': None}
            if not query:
                vw['notes'].append('skipped: the model holds no SQL query for this view')
            else:
                parse_view(vw, query, by_code, vcode)
            views.append(vw)
        # create views that others select from first
        order, seen = [], set()
        byname = {v['name']: v for v in views}

        def visit(v, depth=0):
            if v['name'] in seen or depth > 50:
                return
            seen.add(v['name'])
            for d in v.get('_depends', []):
                if d in byname:
                    visit(byname[d], depth + 1)
            order.append(v)
        for v in views:
            visit(v)
        for v in order:
            v.pop('_depends', None)
        return order

    # ---------- glossary ----------

    def subject_areas(self):
        """Categories: packages, and diagrams that show part of the model. A diagram showing every table isn't one."""
        all_tables = set(self.ent_of_table)
        areas = []
        for p in self.defined('Package'):
            tabs = {t.get('Id') for t in p.iter(O + 'Table') if t.get('Id') in all_tables}
            if tabs:
                areas.append((text(p, 'Name') or text(p, 'Code'), self.definition(p), tabs, 'package'))
        for d in self.defined('PhysicalDiagram'):
            tabs = set()
            for s in d.iter(O + 'TableSymbol'):
                tabs |= {t.get('Id') for t in self.ref(s, 'Object', 'Table') if t.get('Id') in all_tables}
            if tabs and (tabs != all_tables or len(all_tables) == 1) and not any(tabs == a[2] for a in areas):
                areas.append((text(d, 'Name') or text(d, 'Code'), self.definition(d), tabs, 'diagram'))
        return areas

    def build_glossary(self, m, schema, root):
        areas = self.subject_areas()
        categories = [{'name': root, 'path': '', 'description': f'Business terms from the PowerDesigner model {m["model"]}'}]
        areas_of = {}
        for name, definition, tabs, kind in areas:
            categories.append({'name': name, 'path': root,
                               'description': definition or f'PowerDesigner {kind} {name}'})
            for tid in tabs:
                areas_of.setdefault(self.ent_of_table[tid]['id'], []).append(root + SEP + name)
        for eid, paths in areas_of.items():
            ename = next(e['entity'] for e in self.entities if e['id'] == eid).lower()
            named = [p for p in paths if p.split(SEP)[-1].lower() in ename]
            if named:
                paths.insert(0, paths.pop(paths.index(named[0])))

        terms, notes = {}, []

        def add_term(name, definition, cats, source):
            key = name.lower()
            t = terms.get(key)
            if t is None:
                terms[key] = {'name': name, 'definition': definition, 'categories': list(cats),
                              'abbreviation': '', 'source': source}
            else:
                if not t['definition'] and definition:
                    t['definition'] = definition
                elif definition and t['definition'] and definition.strip() != t['definition'].strip():
                    notes.append(f'"{name}" has different definitions in {t["source"]} and {source}; kept the first')
                t['categories'] += [c for c in cats if c not in t['categories']]
            return terms[key]['name']

        assignments, term_of_col, evidence = [], {}, {}
        for e in self.entities:
            cats = areas_of.get(e['id']) or [root]
            assignments.append({'asset_type': 'table', 'table': e['table'], 'column': '',
                                'term': add_term(e2p.term_name(e['entity']), e['definition'], cats, f'table {e["code"]}')})
        for e in self.entities:
            cats = areas_of.get(e['id']) or [root]
            for c in e['columns']:
                origin, seen = c['id'], set()
                while origin in self.parent_col and origin not in seen:   # a foreign key takes its parent's term
                    seen.add(origin)
                    origin = self.parent_col[origin]
                if origin not in term_of_col:
                    oc = self.col_obj[origin]
                    oent = next(x for x in self.entities if x['table'] == self.col_of[origin][0])
                    term_of_col[origin] = add_term(e2p.term_name(oc['attribute']), oc['definition'],
                                                   areas_of.get(oent['id']) or [root], f'column {oent["code"]}.{oc["code"]}')
                term = term_of_col[c['id']] = term_of_col[origin]
                ev = evidence.setdefault(term, {'domains': set(), 'entities': set()})
                if c['_domain']:
                    ev['domains'].add(c['_domain'])
                ev['entities'].add(e['entity'])
                assignments.append({'asset_type': 'column', 'table': e['table'], 'column': c['column'], 'term': term})
        col_terms = {(x['table'], x['column']): x['term'] for x in assignments if x['asset_type'] == 'column'}
        for v in m['views']:
            if not v.get('_toks'):
                continue
            alias_table = {s['alias']: s['table'] for s in v['sources']}
            for c in v['columns']:
                hit = re.fullmatch(r'(\w+)\."([^"]+)"', c['sql'])
                term = col_terms.get((alias_table.get(hit.group(1)), hit.group(2))) if hit else None
                if term:
                    assignments.append({'asset_type': 'view column', 'table': v['name'], 'column': c['column'], 'term': term})

        # lists of values -> reference data: one per domain, and one per column with its own list
        reference, by_domain = [], {}
        for e in self.entities:
            for c in e['columns']:
                if c['_values']:
                    if c['_domain'] and c['_values'] == c['_domain_values']:
                        by_domain.setdefault(c['_domain'], (c['_values'], []))[1].append((e['table'], c['column']))
                    else:
                        reference.append({'name': f'{e["table"]} {c["column"]}', 'values': c['_values'],
                                          'columns': [(e['table'], c['column'])]})
                elif c['_domain_values']:
                    by_domain.setdefault(c['_domain'], (c['_domain_values'], []))[1].append((e['table'], c['column']))
        for d in self.domains.values():
            if d['values'] and d['name'] not in by_domain:
                by_domain[d['name']] = (d['values'], [])
        for name, (values, cols) in by_domain.items():
            reference.insert(0, {'name': name, 'values': values, 'columns': cols})

        # extended attributes and owners -> custom properties. Only attributes from the model's own extensions:
        # the DBMS definition and PowerDesigner's built-in ones (e.g. Analysis) hold tool settings, not metadata.
        own = {text(x, 'Code') for x in self.defined('ExtendedModelDefinition')} | \
              {text(x, 'Name') for x in self.defined('ExtendedModelDefinition')}
        props, skipped = [], 0
        for e in self.entities:
            if e['owner']:
                props.append({'table': e['table'], 'column': '', 'property': 'Owner', 'value': e['owner']})
            for col, exts in [('', e['_ext'])] + [(c['column'], c['_ext']) for c in e['columns']]:
                for ext, attr, val in exts:
                    if not val.strip() or val.strip() == '<None>':
                        continue
                    if ext not in own:
                        skipped += 1
                        continue
                    props.append({'table': e['table'], 'column': col, 'property': f'{ext}.{attr}', 'value': val.strip()})
        if skipped:
            notes.append(f'{skipped} extended attribute values from the DBMS or built-in PowerDesigner extensions '
                         f'were left out of the custom properties')

        suggestions = e2p.suggest_classifications(terms, evidence, assignments)
        for s in suggestions:
            s['reason'] = s['reason'].replace('erwin domain', 'PowerDesigner domain')
        return {'schema': schema, 'categories': categories, 'terms': list(terms.values()),
                'assignments': [x for x in assignments if x['term']], 'reference_data': reference,
                'custom_properties': props, 'notes': notes, 'classification_suggestions': suggestions}


# ---------- view SQL: tokenise, resolve against the model, render per dialect ----------

TOKEN = re.compile(r"""
    (?P<ws>\s+) | (?P<comment>--[^\n]*|/\*.*?\*/) |
    (?P<str>'(?:[^']|'')*') | (?P<qid>"(?:[^"]|"")+"|`[^`]+`|\[[^\]]+\]) |
    (?P<num>\d+(?:\.\d+)?) | (?P<word>[A-Za-z_\#@$][\w$\#@]*) | (?P<op><>|!=|<=|>=|\|\||::|.)
""", re.X | re.S)


def tokenize(sql):
    out = []
    for m in TOKEN.finditer(sql):
        kind = m.lastgroup
        val = m.group(kind)
        if kind == 'qid':
            kind, val = 'word', val[1:-1].replace('""', '"')
            out.append({'k': 'word', 'v': val, 'quoted': True})
        else:
            out.append({'k': kind, 'v': val})
    return out


def parse_view(vw, query, by_code, vcode):
    toks = tokenize(query)
    sig = [i for i, t in enumerate(toks) if t['k'] not in ('ws', 'comment')]
    low = lambda i: toks[i]['v'].lower() if toks[i]['k'] == 'word' and not toks[i].get('quoted') else None
    broken, notes = [], vw['notes']
    alias_tab = {}       # alias (lower) -> entity dict or view name
    sources, depends = [], []

    # merge dotted names into one token: a.b(.c)
    merged, i = [], 0
    while i < len(toks):
        t = toks[i]
        if t['k'] == 'word':
            parts = [t['v']]
            j = i + 1
            while j + 1 < len(toks) and toks[j]['v'] == '.' and toks[j + 1]['k'] in ('word',) :
                parts.append(toks[j + 1]['v'])
                j += 2
            if j + 1 < len(toks) and toks[j]['v'] == '.' and toks[j + 1]['v'] == '*':
                merged.append({'k': 'star', 'v': '.'.join(parts) + '.*', 'parts': parts})
                i = j + 2
                continue
            merged.append({'k': 'name' if len(parts) > 1 else 'word', 'v': '.'.join(parts), 'parts': parts,
                           'quoted': t.get('quoted')})
            i = j
        else:
            merged.append(t)
            i += 1
    toks = merged
    sig = [i for i, t in enumerate(toks) if t['k'] not in ('ws', 'comment')]

    def kw(i):
        t = toks[i]
        return t['v'].lower() if t['k'] == 'word' and not t.get('quoted') else None

    # FROM lists: table [as] alias, comma or JOIN separated
    for n, i in enumerate(sig):
        if kw(i) != 'from':
            continue
        k, depth, expect_table = n + 1, 0, True
        while k < len(sig):
            t = toks[sig[k]]
            w = kw(sig[k])
            if t['v'] == '(':
                if expect_table:   # derived table: skip to its alias
                    d = 1
                    k += 1
                    while k < len(sig) and d:
                        d += {'(': 1, ')': -1}.get(toks[sig[k]]['v'], 0)
                        k += 1
                    if k < len(sig) and kw(sig[k]) == 'as':
                        k += 1
                    if k < len(sig) and toks[sig[k]]['k'] == 'word' and kw(sig[k]) not in SQL_WORDS:
                        alias_tab[toks[sig[k]]['v'].lower()] = None
                        k += 1
                    expect_table = False
                    continue
                depth += 1
            elif t['v'] == ')':
                if depth == 0:
                    break
                depth -= 1
            elif depth == 0 and (w in FROM_END or t['v'] == ';'):
                break
            elif depth == 0 and t['v'] == ',':
                expect_table = True
            elif depth == 0 and w in JOIN_WORDS:
                expect_table = w == 'join' or w == 'straight_join'
            elif depth == 0 and w == 'on':
                expect_table = False
            elif depth == 0 and expect_table and t['k'] in ('word', 'name'):
                tname = t['parts'][-1]
                ent = by_code.get(tname.lower())
                view = vcode.get(tname.lower()) if ent is None else None
                if ent is None and view is None:
                    broken.append(f'table {tname} is not in the model')
                    t['k'] = 'badtable'
                else:
                    t['k'], t['target'] = 'table', (ent['table'] if ent else view)
                    if view:
                        depends.append(view)
                alias = tname
                a = k + 1
                if a < len(sig) and kw(sig[a]) == 'as':
                    a += 1
                if a < len(sig) and toks[sig[a]]['k'] == 'word' and kw(sig[a]) not in SQL_WORDS:
                    alias = toks[sig[a]]['v']
                    toks[sig[a]]['k'] = 'alias'
                    k = a
                prev = alias_tab.get(alias.lower(), ent if ent else view)
                if prev is not (ent if ent else view) and prev is not None:
                    notes.append(f'REVIEW: alias {alias} names two different tables; columns are checked against the first')
                else:
                    alias_tab[alias.lower()] = ent if ent else view
                if ent and not any(s['alias'] == alias for s in sources):
                    sources.append({'entity_id': ent['id'], 'table': ent['table'], 'alias': alias})
                if tname.lower() != alias.lower():
                    alias_tab.setdefault(tname.lower(), ent if ent else view)
                expect_table = False
            k += 1

    # select-list aliases and column references
    for i in sig:
        t = toks[i]
        if t['k'] == 'name':
            qual, col = t['parts'][-2], t['parts'][-1]
            if qual.lower() not in alias_tab:
                broken.append(f'{t["v"]}: {qual} is not a table or alias in the query')
                continue
            ent = alias_tab[qual.lower()]
            if ent is None or isinstance(ent, str):
                t['k'], t['alias'], t['col'] = 'ref', qual, col   # derived table or view: column unchecked
                continue
            c = next((c for c in ent['columns'] if c['code'].lower() == col.lower() or c['column'] == col.lower()), None)
            if c is None:
                broken.append(f'{t["v"]}: {ent["code"]} has no column {col}')
                continue
            t['k'], t['alias'], t['col'], t['coldef'] = 'ref', qual, c['column'], c
        elif t['k'] == 'star' and t['parts'][-1:] and t['parts'][-1].lower() not in alias_tab:
            broken.append(f'{t["v"]}: {t["parts"][-1]} is not a table or alias in the query')
    for n, i in enumerate(sig):
        if kw(i) == 'as' and n + 1 < len(sig) and toks[sig[n + 1]]['k'] in ('str', 'word'):
            t = toks[sig[n + 1]]
            if t['k'] == 'str' or kw(sig[n + 1]) not in SQL_WORDS:
                t['k'], t['v'] = 'outalias', snake(t['v'][1:-1] if t['v'].startswith("'") else t['v'])
    # MySQL also allows a bare string as a column alias: expr 'Name'
    vw['sources'] = sources
    vw['_depends'] = depends

    # output columns from the first SELECT's list
    first = next((n for n, i in enumerate(sig) if kw(i) == 'select'), None)
    cols, taken = [], set()
    if first is not None:
        items, cur, depth = [], [], 0
        for i in range(sig[first] + 1, len(toks)):
            t = toks[i]
            if t['k'] in ('ws', 'comment'):
                cur.append(t)
                continue
            if t['v'] == '(':
                depth += 1
            elif t['v'] == ')':
                depth -= 1
            if depth < 0 or (depth == 0 and kw(i) == 'from'):
                break
            if depth == 0 and t['v'] == ',':
                items.append(cur)
                cur = []
            elif not (depth == 0 and kw(i) in ('distinct', 'all', 'top') and not items
                      and not any(x['k'] not in ('ws', 'comment') for x in cur)):
                cur.append(t)
        if cur:
            items.append(cur)
        for n, item in enumerate(items):
            solid = [t for t in item if t['k'] not in ('ws', 'comment')]
            if not solid:
                continue
            alias = solid[-1]['v'] if solid[-1]['k'] == 'outalias' else None
            if alias:   # drop "[as] alias" from the expression
                cut = max(i for i, t in enumerate(item) if t is solid[-1])
                if len(solid) > 1 and kw_of(solid[-2]) == 'as':
                    cut = max(i for i, t in enumerate(item) if t is solid[-2])
                item = item[:cut]
            item = [t for t in item]
            while item and item[0]['k'] in ('ws', 'comment'):
                item.pop(0)
            expr = [t for t in item if t['k'] not in ('ws', 'comment')]
            simple = len(expr) == 1 and expr[0]['k'] == 'ref'
            if alias:
                name = alias
            elif simple:
                name = expr[0]['col'].lower() if isinstance(expr[0]['col'], str) else str(expr[0]['col'])
            elif len(expr) == 1 and expr[0]['k'] == 'word':
                name = snake(expr[0]['v'])
            elif len(expr) == 1 and expr[0]['k'] == 'star':
                name = '*'
            else:
                name = f'expr_{n + 1}'
            name = unique(snake(name)[:PG_MAX_IDENT] if name != '*' else '*', taken)
            taken.add(name)
            src = re.sub(r'\s+', ' ', ''.join(t['v'] for t in item)).strip()
            if simple and expr[0].get('coldef'):
                sql = f'{expr[0]["alias"]}.{qi(expr[0]["col"])}'
                definition = expr[0]['coldef']['definition']
            else:
                sql = re.sub(r'\s+', ' ', render(item, 'postgres', '', {})).strip()
                definition = f'Derived: {src}' if not simple else ''
            cols.append({'column': name, 'sql': sql, 'definition': definition})
    vw['columns'] = cols

    # joins shown in the viewer: alias.col = alias.col in the query
    for n in range(len(sig) - 2):
        a, op, b = toks[sig[n]], toks[sig[n + 1]], toks[sig[n + 2]]
        if a['k'] == 'ref' and b['k'] == 'ref' and op['v'] == '=' and a['alias'] != b['alias']:
            src = next((s for s in sources if s['alias'] == b['alias']), None)
            if src:
                vw['joins'].append({'source': src, 'on': [(a['alias'], a['col'], b['alias'], b['col'])]})

    if broken:
        notes.append('skipped: ' + '; '.join(dict.fromkeys(broken)) + '. The view is written as a comment only')
        return
    vw['query'] = True
    vw['_toks'] = toks   # rendered per dialect by view_sql()


def kw_of(t):
    return t['v'].lower() if t['k'] == 'word' and not t.get('quoted') else None


def render(toks, dialect, schema, notes):
    """Turn the resolved tokens back into SQL for one dialect."""
    if dialect == 'databricks':
        q = lambda s: '`' + s.replace('`', '``') + '`'
    else:
        q = qi
    out = []
    sig = [t for t in toks if t['k'] not in ('ws', 'comment')]
    nxt = {id(sig[i]): sig[i + 1] if i + 1 < len(sig) else None for i in range(len(sig))}
    prv = {id(sig[i]): sig[i - 1] if i > 0 else None for i in range(len(sig))}
    for t in toks:
        k, v = t['k'], t['v']
        if k == 'table':
            v = f'{q(schema)}.{q(t["target"])}' if schema else q(t['target'])
        elif k == 'ref':
            v = f'{t["alias"]}.{q(t["col"])}'
            cd = t.get('coldef')
            n = nxt.get(id(t))
            nn = nxt.get(id(n)) if n is not None else None
            if cd and BOOL_TYPES.match(cd['datatype'] or '') and n is not None and n['v'] in ('=', '<>', '!=') \
                    and nn is not None and nn['k'] == 'num' and nn['v'] in ('0', '1') and dialect != 'sqlserver':
                nn['_bool'] = 'true' if nn['v'] == '1' else 'false'
        elif k == 'outalias':
            v = q(v)
        elif k == 'num' and t.get('_bool'):
            v = t.pop('_bool')
        elif k == 'word' and not t.get('quoted'):
            lw = v.lower()
            n = nxt.get(id(t))
            if lw in FUNCS[dialect] and n is not None and n['v'] == '(':
                v = FUNCS[dialect][lw]
            elif dialect == 'sqlserver' and lw in ('true', 'false'):
                v = '1' if lw == 'true' else '0'
        elif k == 'word':
            v = q(v)
        elif k == 'op' and v == '||' and dialect == 'sqlserver':
            v = '+'
        out.append(v)
    return ''.join(out)


def view_sql(v, schema, dialect):
    """The view's SELECT for one dialect, and notes about what was changed."""
    notes = []
    body = render(v['_toks'], dialect, schema, notes).strip().rstrip(';').strip()
    keep_last = dialect != 'sqlserver'
    body2, removed = strip_order_by_rendered(body, keep_last)
    if removed:
        notes.append('ORDER BY removed: ' + ('SQL Server views cannot be ordered'
                                              if not keep_last else 'an ORDER BY before UNION is not valid SQL'))
    return body2, notes


def strip_order_by_rendered(sql, keep_last):
    # tokenize() turns quoted identifiers into words; re-quote them in the dialect they came in
    toks = tokenize(sql)
    raw = [m.group(0) for m in TOKEN.finditer(sql)]
    depth, spans, start = 0, [], None
    sig = [i for i, t in enumerate(toks) if t['k'] not in ('ws', 'comment')]
    for n, i in enumerate(sig):
        t = toks[i]
        w = t['v'].lower() if t['k'] == 'word' and not t.get('quoted') else None
        if t['v'] == '(' and t['k'] == 'op':
            depth += 1
        elif t['v'] == ')' and t['k'] == 'op':
            depth -= 1
        elif depth == 0 and w == 'order' and n + 1 < len(sig) and str(toks[sig[n + 1]]['v']).lower() == 'by':
            start = i
        elif depth == 0 and start is not None and w in ('union', 'intersect', 'except'):
            spans.append((start, i, True))
            start = None
    if start is not None:
        spans.append((start, len(toks), False))
    removed = 0
    for s, e, before_union in reversed(spans):
        if before_union or not keep_last:
            raw[s:e] = ['\n']
            removed += 1
    return ''.join(raw).strip(), removed


def views_ddl(m, schema, dialect):
    """The views, after the tables' transaction: each on its own so one the database rejects doesn't stop the rest."""
    out = []
    nq = lambda s: "N'" + s.replace("'", "''") + "'"
    for v in m['views']:
        out.append('')
        out.append(f'-- PowerDesigner view {v["view"]}')
        for n in v['notes']:
            out.append(f'-- {n}')
        if not v.get('_toks'):
            if v['user_sql']:
                out.append('-- the view\'s SQL in the model:')
                out += ['--   ' + ln for ln in v['user_sql'].replace('\r', '').strip().splitlines()]
            continue
        body, notes = view_sql(v, schema, dialect)
        for n in notes:
            out.append(f'-- {n}')
        if dialect == 'postgres':
            stmts = [f'CREATE VIEW {qi(schema)}.{qi(v["name"])} AS\n{body}']
            if v['definition']:
                stmts.append(f'COMMENT ON VIEW {qi(schema)}.{qi(v["name"])} IS {ql(v["definition"])}')
            for c in v['columns']:
                if c['definition'] and c['column'] != '*':
                    stmts.append(f'COMMENT ON COLUMN {qi(schema)}.{qi(v["name"])}.{qi(c["column"])} IS {ql(c["definition"])}')
            out.append('DO $pdm$\nBEGIN\n' + ''.join(f'  EXECUTE {ql(s)};\n' for s in stmts) +
                       f'EXCEPTION WHEN others THEN\n  RAISE WARNING \'view %.% not created: %\', {ql(schema)}, '
                       f'{ql(v["name"])}, SQLERRM;\nEND\n$pdm$;')
        elif dialect == 'sqlserver':
            create = f'CREATE VIEW {qi(schema)}.{qi(v["name"])} AS\n{body}'
            stmts = [f'EXEC({nq(create)});']
            def describe(text_, column=None):
                args = [f"@name = N'MS_Description', @value = {nq(text_)}", f"@level0type = N'SCHEMA', @level0name = {nq(schema)}",
                        f"@level1type = N'VIEW', @level1name = {nq(v['name'])}"]
                if column:
                    args.append(f"@level2type = N'COLUMN', @level2name = {nq(column)}")
                return 'EXEC sys.sp_addextendedproperty ' + ', '.join(args) + ';'
            if v['definition']:
                stmts.append(describe(v['definition']))
            for c in v['columns']:
                if c['definition'] and c['column'] != '*':
                    stmts.append(describe(c['definition'], c['column']))
            out.append('BEGIN TRY\n' + '\n'.join('  ' + s for s in stmts) +
                       f"\nEND TRY\nBEGIN CATCH\n  PRINT N'view {schema}.{v['name']} not created: ' + ERROR_MESSAGE();\nEND CATCH;")
        else:
            lit = lambda s: "'" + s.replace('\\', '\\\\').replace("'", "\\'") + "'"
            bq = lambda s: '`' + s.replace('`', '``') + '`'
            head = f'CREATE VIEW {bq(schema)}.{bq(v["name"])}'
            if v['definition']:
                head += f'\nCOMMENT {lit(v["definition"])}'
            out.append(f'{head}\nAS {body};')
    return out


def ddl(m, schema, dialect):
    tables_only = dict(m, views=[])
    sql = e2p.ddl(tables_only, schema, dialect).rstrip('\n').split('\n')
    if dialect == 'sqlserver':
        sql.append('')
        sql.append('-- Views run after the commit, each in its own TRY block: one that fails is reported, the rest go on.')
    elif dialect == 'postgres':
        sql.append('')
        sql.append('-- Views run after the commit, each in its own block: one that fails is a warning, the rest go on.')
    elif m['views']:
        sql.append('')
        sql.append('-- Views: PowerDesigner stores each view as SQL for the model\'s target database, translated lightly here.')
    return '\n'.join(sql + views_ddl(m, schema, dialect)) + '\n'


def public_views(m):
    """Views without the internal token lists, for model.json."""
    out = []
    for v in m['views']:
        v2 = {k: val for k, val in v.items() if not k.startswith('_') and k != 'query'}
        v2['created'] = bool(v.get('_toks'))
        if v.get('_toks'):
            v2['sql'] = {d: view_sql(v, m.get('_schema', ''), d)[0] for d in ('postgres', 'sqlserver', 'databricks')}
        out.append(v2)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('model', help='path to the .pdm file (XML)')
    ap.add_argument('--schema', help='schema to create (default: model file name in snake_case)')
    ap.add_argument('--out', help='SQL file to write (default: <schema>.<dialect>.sql next to the model)')
    ap.add_argument('--dialect', choices=['postgres', 'sqlserver', 'databricks'], default='postgres')
    ap.add_argument('--metadata', metavar='DIR', help='also write model.json and tables/columns/relationships CSVs here')
    ap.add_argument('--glossary', metavar='DIR', help='also write the governance files (glossary.csv etc.) here')
    ap.add_argument('--category', help='root glossary category (default: model file name)')
    args = ap.parse_args()

    base = os.path.splitext(os.path.basename(args.model))[0]
    schema = args.schema or snake(base)
    out = args.out or os.path.join(os.path.dirname(os.path.abspath(args.model)), f'{schema}.{args.dialect}.sql')
    model = PdmModel(args.model)
    m = model.build()
    m['_schema'] = schema
    if not m['entities']:
        sys.exit(f'No tables found in {args.model}. Is it a physical data model (.pdm)?')
    script = ddl(m, schema, args.dialect)
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    with open(out, 'w', encoding='utf-8') as f:
        f.write(script)
    if args.glossary:
        g = model.build_glossary(m, schema, args.category or base)
        e2p.write_glossary(g, args.glossary)
    if args.metadata:
        mm = {k: v for k, v in m.items() if not k.startswith('_')}
        mm['views'] = public_views(m)
        e2p.write_metadata(mm, args.metadata)

    fks = sum(1 for line in script.splitlines() if 'FOREIGN KEY' in line and not line.startswith('--'))
    made = [v for v in m['views'] if v.get('_toks')]
    ncols = sum(len(e['columns']) for e in m['entities'])
    print(f'{m["model"]}: {len(m["entities"])} tables ({ncols} columns), {fks} foreign keys, '
          f'{len(made)} of {len(m["views"])} views -> {out} (schema "{schema}")')
    for r in m['relationships']:
        if not r['child_columns']:
            print(f'  reference {r["name"]}: no joined columns in the model; no foreign key written')
    for v in m['views']:
        for n in v['notes']:
            print(f'  view {v["name"]}: {n}')
    if m['business_rules']:
        print(f'  {len(m["business_rules"])} business rules (in model.json; not in the SQL)')
    if args.glossary:
        print(f'  glossary: {len(g["categories"])} categories, {len(g["terms"])} terms, '
              f'{len(g["assignments"])} term assignments, {len(g["reference_data"])} reference data sets, '
              f'{len(g["custom_properties"])} custom property values -> {args.glossary}')
        extra = sum(max(0, len(t['categories']) - 2) for t in g['terms'])
        if extra:
            print(f'  glossary: {extra} additional secondary categories (beyond one per term) are in '
                  f'extra_secondary_categories.csv; add them after the import')
        for n in g['notes']:
            print(f'  glossary: {n}')


if __name__ == '__main__':
    main()
