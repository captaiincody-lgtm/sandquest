# Turns docs/guide/*.md into Word files, one per tab: python3 tools/guide/to_docx.py <output folder>. Needs python-docx.
# Knows only what tests/guide.gd writes: #, ##, ### headings, paragraphs with **bold**, "- " lists and pipe tables.
import glob, os, re, sys
from docx import Document
from docx.shared import Pt
H = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'docs', 'guide'); out = sys.argv[1]; os.makedirs(out, exist_ok=True)
def words(p, s, bold=False):
    for i, t in enumerate(re.split(r'\*\*', s)):
        if t: p.add_run(t).bold = bold or i % 2 == 1
for f in sorted(glob.glob(H + '/[0-9]*.md')):
    d = Document(); L = open(f).read().split('\n'); i = 0
    while i < len(L):
        s = L[i]
        if s.startswith('|'):
            rows = []
            while i < len(L) and L[i].startswith('|'): rows.append([c.strip() for c in L[i].strip('|').split(' | ')] if not set(L[i]) <= set('|- ') else None); i += 1
            rows = [r for r in rows if r]; n = len(rows[0]); t = d.add_table(len(rows), n); t.style = 'Table Grid'
            tr = t.rows[0]._tr.get_or_add_trPr(); from docx.oxml import OxmlElement; tr.append(OxmlElement('w:tblHeader'))
            cells = t._cells
            for y, r in enumerate(rows):
                assert len(r) == n, (f, r)
                for x, c in enumerate(r): words(cells[y * n + x].paragraphs[0], c, y == 0)
            continue
        m = re.match(r'(#+) (.*)', s)
        if m: d.add_heading(m[2], len(m[1]))
        elif s.startswith('- '): words(d.add_paragraph(style='List Bullet'), s[2:])
        elif s.strip(): words(d.add_paragraph(), s)
        i += 1
    d.save(os.path.join(out, os.path.basename(f)[:-3] + '.docx'))
