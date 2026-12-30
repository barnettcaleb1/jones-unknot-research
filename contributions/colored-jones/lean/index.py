"""Index the declarations selected by check.py. Python 3.11+, standard library.

This checks references in the saved text, not the proof terms. Use check.py
for a clean Lean build. Keep the input syntax deliberately narrow, failing on
an ambiguous anchor instead of silently linking to a different theorem.
"""
import argparse
import json
from pathlib import Path
import re
import tomllib

ROOT = Path(__file__).resolve().parent
REPORT = re.compile(
    r"^'(.+?)' (?:does not depend on any axioms|depends on axioms:\s*\[([^]]*)\])$",
    re.M,
)
DEFINITION = re.compile(
    r"^[ \t]*(?:(?:private|protected|noncomputable) )?"
    r"(?:def|theorem|lemma|instance|abbrev)\s+([\w.']+)", re.M,
)


def require(ok, msg):
    if not ok:
        raise SystemExit(msg)


def inventory():
    toolchain = (ROOT / 'lean-toolchain').read_text().strip()
    lake = tomllib.loads((ROOT / 'lakefile.toml').read_text())
    roots = lake['lean_lib'][0]['roots']
    files = {p.stem for p in ROOT.glob('*.lean')}
    require(set(roots) == files and len(roots) == len(files), 'Check the Lake roots')
    header, *blocks = (ROOT / 'audit.txt').read_text().strip().split('\n\n')
    require(header.startswith('Lean ' + toolchain.split(':v')[-1] + ' '), 'Wrong toolchain')
    entries = {}
    names = set()
    for block in blocks:
        file, transcript = block.split('\n', 1)
        module = file.removesuffix('.lean')
        require(module in files and file == module+'.lean' and module not in entries, file)
        src = (ROOT / file).read_text()
        imports = re.findall(r'^import\s+([\w.]+)', src, re.M)
        local = [name for name in imports if name in files]
        require(set(local) <= entries.keys(), 'Check import order in ' + file)
        comment = src.split('/-!', 1)[1].split('-/', 1)[0].strip()
        title = (comment.splitlines()[0][2:] if comment.startswith('# ')
                 else re.split(r'\.(?:\s|$)', ' '.join(comment.split()), maxsplit=1)[0])
        positions = [(m[1], src.count('\n', 0, m.start())+1) for m in DEFINITION.finditer(src)]
        require(not REPORT.sub('', transcript).strip(), 'Unreadable axiom lines in ' + file)
        declarations = []
        queries = re.findall(r'^#print axioms\s+(\S+)', src, re.M)
        reports = REPORT.findall(transcript)
        require(len(queries) == len(reports), 'Check axiom queries in ' + file)
        for query, (name, deps) in zip(queries, reports):
            require(name == query or name.endswith('.'+query), 'Wrong axiom report for ' + query)
            hits = [ln for ident, ln in positions if name == ident or name.endswith('.'+ident)]
            require(len(hits) == 1 and name not in names, 'Ambiguous declaration ' + name)
            names.add(name)
            axioms = [a.strip() for a in deps.split(',') if a.strip()]
            require(set(axioms) <= {'Classical.choice', 'Quot.sound', 'propext'}, name)
            declarations.append(dict(name=name, line=hits[0], axioms=axioms))
        require(len(declarations) == src.count('#print axioms') > 0, 'Report count in ' + file)
        entries[module] = dict(file=file, title=title, imports=imports,
                               local=local, declarations=declarations)
    require(entries.keys() == files, 'A module is missing from audit.txt')
    return dict(toolchain=toolchain, modules=entries, count=len(names))


def markdown(data):
    entries = data['modules']
    out = ['# Lean declaration index', '',
           '[Proof boundaries](../REVIEW.md) · [Build instructions](../README.md#reproduce-the-checks) · [Axiom transcript](audit.txt)', '',
           f'{data["count"]} selected declarations in {len(entries)} modules. '
           'Each name links to its statement. Read the surrounding section variables and hypotheses '
           'before applying a result to a knot. The middle column lists direct imports from this companion only.', '',
           'For a machine-readable copy with line numbers, imports and axiom dependencies run '
           '`python3 index.py --json` here. Regenerate this page with `python3 index.py --write` '
           'after updating the transcript. The index check reads source and saved reports. '
           'Use `check.py` to recompile the proofs.', '',
           '| Module | Imports | Selected declarations |', '|---|---|---|']
    for module in sorted(entries, key=str.casefold):
        d = entries[module]
        title = d['title'].replace('|', r'\|')
        local = ', '.join('[' + n + '](' + n + '.lean)' for n in d['local']) or '—'
        links = ' · '.join('[`{name}`]({file}#L{line})'.format(file=d['file'], **decl)
                           for decl in d['declarations'])
        out.append(f'| [{module}]({d["file"]})<br>{title} | {local} | {links} |')
    return '\n'.join(out)+'\n'


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    action = parser.add_mutually_exclusive_group(required=True)
    for key in ['check', 'write', 'json']:
        action.add_argument('--'+key, action='store_true')
    args = parser.parse_args()
    data = inventory()
    page = ROOT / 'INDEX.md'
    if args.json:
        print(json.dumps(data, ensure_ascii=False, indent=2))
    elif args.write:
        page.write_text(markdown(data))
    else:
        require(page.read_text() == markdown(data), 'Regenerate INDEX.md with --write')
        print(f'{len(data["modules"])} modules, {data["count"]} declaration links checked.')
