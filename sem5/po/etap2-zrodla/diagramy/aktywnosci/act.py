import html

S = '#222'
PS = 12
FS = 12.5
LFS = 11


def esc(t):
    return html.escape(t)


class Diagram:
    def __init__(self, lanes, height):
        self.lanes = lanes
        self.height = height
        self.n = {}
        self.edges = []
        self.texts = []
        self.bars = []
        self.notes = []
        self.dashes = []

    def lx(self, i):
        return sum(w for _, w in self.lanes[:i])

    def cx(self, lane, dx=0):
        return self.lx(lane) + self.lanes[lane][1] / 2 + dx

    def _node(self, key, kind, lane, y, dx, w, h, text=None):
        self.n[key] = dict(kind=kind, x=self.cx(lane, dx), y=y, w=w, h=h, text=text, pins=[])

    def action(self, key, lane, y, text, dx=0, w=210, h=48):
        self._node(key, 'action', lane, y, dx, w, h, text)

    def store(self, key, lane, y, text, dx=0, w=230):
        self._node(key, 'store', lane, y, dx, w, 22 + 15 * (text.count('\n') + 1), text)

    def decision(self, key, lane, y, dx=0):
        self._node(key, 'decision', lane, y, dx, 30, 40)

    def start(self, key, lane, y, dx=0):
        self._node(key, 'start', lane, y, dx, 22, 22)

    def end(self, key, lane, y, dx=0):
        self._node(key, 'end', lane, y, dx, 24, 24)

    def bar(self, key, lane, y, x0, x1):
        self.n[key] = dict(kind='bar', x=(x0 + x1) / 2, y=y, w=x1 - x0, h=7, pins=[])

    def note(self, x, y, w, h, text):
        self.notes.append((x, y, w, h, text))

    def dash(self, pts):
        self.dashes.append(pts)

    def side(self, key, s, off=0):
        n = self.n[key]
        return {'l': (n['x'] - n['w'] / 2, n['y'] + off), 'r': (n['x'] + n['w'] / 2, n['y'] + off),
                't': (n['x'] + off, n['y'] - n['h'] / 2), 'b': (n['x'] + off, n['y'] + n['h'] / 2)}[s]

    def at(self, key, x=None, y=None):
        n = self.n[key]
        return (n['x'] if x is None else x, n['y'] if y is None else y)

    def pin(self, key, s, off=0, label=None, lpos=None):
        bx, by = self.side(key, s, off)
        d = {'r': (PS / 2, 0), 'l': (-PS / 2, 0), 't': (0, -PS / 2), 'b': (0, PS / 2)}[s]
        px, py = bx + d[0], by + d[1]
        self.n[key]['pins'].append((px, py))
        if label:
            lp = lpos or {'r': (PS / 2 + 3, 16, 'start'), 'l': (-PS / 2 - 3, 16, 'end'),
                          't': (PS / 2 + 3, -4, 'start'), 'b': (PS / 2 + 3, 14, 'start')}[s]
            self.texts.append((px + lp[0], py + lp[1], label, lp[2]))
        return (px + d[0], py + d[1])

    def text(self, x, y, t, anchor='start'):
        self.texts.append((x, y, t, anchor))

    def flow(self, pts, label=None, lpos=None, guard=True):
        self.edges.append((pts, label, lpos, guard))

    def svg(self):
        W = sum(w for _, w in self.lanes)
        H = self.height
        top = 34
        o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W+20}" height="{H+top+20}" viewBox="-10 -{top+10} {W+20} {H+top+20}" font-family="Arial" fill="{S}">',
             f'<defs><marker id="ar" viewBox="0 0 12 12" refX="11" refY="6" markerWidth="10" markerHeight="10" orient="auto"><path d="M1,1 L11,6 L1,11" fill="none" stroke="{S}" stroke-width="1.4"/></marker></defs>',
             f'<rect x="0" y="-{top}" width="{W}" height="{H+top}" fill="#fff" stroke="{S}" stroke-width="1.6"/>',
             f'<line x1="0" y1="0" x2="{W}" y2="0" stroke="{S}" stroke-width="1.2"/>']
        for i, (name, w) in enumerate(self.lanes):
            x = self.lx(i)
            if i:
                o.append(f'<line x1="{x}" y1="-{top}" x2="{x}" y2="{H}" stroke="{S}" stroke-width="1.4"/>')
            o.append(f'<text x="{x+w/2}" y="-11" text-anchor="middle" font-size="13">{esc(name)}</text>')
        for x, y, w, h, t in self.notes:
            o.append(f'<path d="M{x},{y} L{x+w-12},{y} L{x+w},{y+12} L{x+w},{y+h} L{x},{y+h} Z M{x+w-12},{y} L{x+w-12},{y+12} L{x+w},{y+12}" fill="#fff" stroke="{S}" stroke-width="1"/>')
            for i, ln in enumerate(t.split('\n')):
                o.append(f'<text x="{x+6}" y="{y+15+i*14}" font-size="{LFS}">{esc(ln)}</text>')
        for pts in self.dashes:
            d = ' '.join(f'{a},{b}' for a, b in pts)
            o.append(f'<polyline points="{d}" fill="none" stroke="{S}" stroke-width="1" stroke-dasharray="5,4"/>')
        for pts, label, lpos, guard in self.edges:
            d = ' '.join(f'{a},{b}' for a, b in pts)
            o.append(f'<polyline points="{d}" fill="none" stroke="{S}" stroke-width="1.2" marker-end="url(#ar)"/>')
            if label:
                t = f'[{label}]' if guard else label
                if lpos:
                    o.append(f'<text x="{lpos[0]}" y="{lpos[1]}" font-size="{LFS}" text-anchor="{lpos[2] if len(lpos) > 2 else "start"}">{esc(t)}</text>')
                else:
                    (x0, y0), (x1, y1) = pts[0], pts[1]
                    if y0 == y1:
                        o.append(f'<text x="{(x0+x1)/2}" y="{y0-5}" font-size="{LFS}" text-anchor="middle">{esc(t)}</text>')
                    else:
                        o.append(f'<text x="{x0+5}" y="{(y0+y1)/2+4}" font-size="{LFS}">{esc(t)}</text>')
        for k, n in self.n.items():
            x, y, w, h = n['x'], n['y'], n['w'], n['h']
            kd = n['kind']
            if kd == 'action':
                o.append(f'<rect x="{x-w/2}" y="{y-h/2}" width="{w}" height="{h}" rx="14" fill="#fff" stroke="{S}" stroke-width="1.3"/>')
            elif kd == 'store':
                o.append(f'<rect x="{x-w/2}" y="{y-h/2}" width="{w}" height="{h}" fill="#fff" stroke="{S}" stroke-width="1.3"/>')
            elif kd == 'decision':
                o.append(f'<polygon points="{x},{y-h/2} {x+w/2},{y} {x},{y+h/2} {x-w/2},{y}" fill="#fff" stroke="{S}" stroke-width="1.3"/>')
            elif kd == 'start':
                o.append(f'<circle cx="{x}" cy="{y}" r="{w/2}" fill="{S}"/>')
            elif kd == 'end':
                o.append(f'<circle cx="{x}" cy="{y}" r="{w/2}" fill="#fff" stroke="{S}" stroke-width="1.3"/><circle cx="{x}" cy="{y}" r="{w/2-5}" fill="{S}"/>')
            elif kd == 'bar':
                o.append(f'<rect x="{x-w/2}" y="{y-h/2}" width="{w}" height="{h}" fill="{S}"/>')
            for px, py in n['pins']:
                o.append(f'<rect x="{px-PS/2}" y="{py-PS/2}" width="{PS}" height="{PS}" fill="#fff" stroke="{S}" stroke-width="1.1"/>')
            if n.get('text'):
                lines = n['text'].split('\n')
                if kd == 'store':
                    lines = ['«DataStore»'] + lines
                y0 = y - (len(lines) - 1) * FS * 0.6
                for i, ln in enumerate(lines):
                    o.append(f'<text x="{x}" y="{y0 + i*FS*1.2 + 4}" text-anchor="middle" font-size="{FS}">{esc(ln)}</text>')
        for x, y, t, a in self.texts:
            for i, ln in enumerate(t.split('\n')):
                o.append(f'<text x="{x}" y="{y+i*13}" text-anchor="{a}" font-size="{LFS}">{esc(ln)}</text>')
        o.append('</svg>')
        return '\n'.join(o)
