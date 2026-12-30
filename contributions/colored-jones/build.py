"""Rebuild jones.pdf after checking the source order and internal PDF links."""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import fitz

here = Path(__file__).resolve().parent
args = argparse.ArgumentParser(description=__doc__)
args.add_argument('--check', action='store_true', help='compare with the PDF on disk without replacing it')
mode = args.parse_args()

def require(valid, message):
    if not valid:
        raise SystemExit(message)

plan = json.loads((here / 'plan.json').read_text())
sections = [key for _, rows in plan for key, title in rows]
require(len(sections) == len(set(sections)), 'Repeated section identifier')
require(sorted(sections) == sorted(f.stem for f in (here / 'sections').glob('*.tex')), 'Section inventory differs')
require(re.findall(r'\\input{sections/([^}]+)}', (here/'body.tex').read_text()) == sections, 'Body order differs')
require(re.findall(r'{note-([^}]+)}', (here/'outline.tex').read_text()) == sections, 'Contents order differs')

def validate(path):
    with fitz.open(path) as doc:
        internal, web = 0, 0
        targets = {}
        outline = doc.get_toc()
        require(len(outline) >= 3 and outline[1] == [1, 'Contents', 2] and
                outline[2][:2] == [1, 'Introduction and main results'], 'Check front bookmarks')
        intro = outline[2][2] - 1
        require(2 <= intro < len(doc), 'Invalid introduction page')
        require(any(link.get('page') == intro for link in doc[1].get_links()),
                'Contents must link to the introduction')
        for page in doc:
            links = page.get_links()
            if page.number >= intro:
                require(any(l.get('page') == 1 for l in links), f'No contents link on p. {page.number+1}')
            for link in links:
                if link['kind'] == fitz.LINK_URI:
                    require(link['uri'].startswith(('https://','http://')), 'Unexpected URI')
                    web += 1
                else:
                    require(0 <= link.get('page', -1) < len(doc), f'Bad link on p. {page.number+1}')
                    internal += 1
                    if 1 <= page.number < intro:
                        targets[link.get('nameddest')] = link['page']
        require('References and source versions' in doc[intro - 1].get_text() and
                'Introduction and main results' in doc[intro].get_text(), 'Check contents and introduction boundary')
        pages = [targets.get('section.'+str(i+1), -1) for i in range(len(sections))]
        require(min(pages) > intro and sorted(set(pages)) == pages, 'Check contents links')
        require(all(1 <= b[2] <= len(doc) for b in doc.get_toc()), 'Bad bookmark')
        print(f'{len(doc)} pages, {len(sections)} sections, {internal} internal links checked, {web} web links counted.')
        return (doc.get_toc(), [page.get_text() for page in doc], pages)

with tempfile.TemporaryDirectory(prefix='jones-paper-') as folder:
    for i in range(3):
        result = subprocess.run(['pdflatex','-no-shell-escape','-file-line-error','-halt-on-error',
                  '-interaction=nonstopmode','-output-directory',folder,'main.tex'],
                  cwd=here,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        require(result.returncode == 0, result.stdout[-2200:].decode(errors='replace'))
    log = (Path(folder)/'main.log').read_text(errors='replace')
    issues = re.findall(r'^.*(?:Warning:|Overfull|Missing character:).*$', log, re.M)
    require(not issues, '\n'.join(issues))
    pdf = Path(folder)/'main.pdf'
    fresh = validate(pdf)
    dest = here/'jones.pdf'
    if mode.check:
        require(fresh == validate(dest), 'Different text, bookmarks or section starts. Review the build environment and regenerate if needed.')
    else:
        shutil.copyfile(pdf, dest)
