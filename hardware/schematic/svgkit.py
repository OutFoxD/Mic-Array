"""Minimal SVG schematic helpers."""
from xml.sax.saxutils import escape

FONT = "DejaVu Sans, Arial, sans-serif"
C = dict(vbus='#c0392b', v33='#c0392b', vsys='#d35400', bat='#1f5fa8', gnd='#222222',
         sck='#e67e22', ws='#b7950b', sda_mic='#27ae60', sdb_mic='#16a085', sda='#2e86c1',
         scl='#8e44ad', int='#d81b60', led='#795548', usb='#00897b', adc='#5d6d7e', wire='#333333')


class Svg:
    def __init__(self, w, h):
        self.w, self.h, self.items = w, h, []

    def add(self, s):
        self.items.append(s)

    def render(self, title=""):
        head = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w} {self.h}" '
                f'width="{self.w}" height="{self.h}" font-family="{FONT}">'
                f'<rect width="100%" height="100%" fill="white"/>')
        return head + "".join(self.items) + "</svg>"

    # --- primitives ---
    def line(self, pts, color=C['wire'], w=2.6, dash=None):
        d = " ".join(f"{x},{y}" for x, y in pts)
        da = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<polyline points="{d}" fill="none" stroke="{color}" stroke-width="{w}" '
                 f'stroke-linejoin="round" stroke-linecap="round"{da}/>')

    def dot(self, x, y, color=C['wire'], r=5):
        self.add(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')

    def text(self, x, y, s, size=15, color='#222', anchor='start', weight='normal', italic=False):
        st = ' font-style="italic"' if italic else ""
        lines = s.split("\n")
        for i, ln in enumerate(lines):
            self.add(f'<text x="{x}" y="{y + i*size*1.25}" font-size="{size}" fill="{color}" '
                     f'text-anchor="{anchor}" font-weight="{weight}"{st}>{escape(ln)}</text>')

    def rect(self, x, y, w, h, fill='#f7f7f7', stroke='#333', sw=2.2, rx=8, dash=None):
        da = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
                 f'stroke="{stroke}" stroke-width="{sw}"{da}/>')

    # --- symbols ---
    def ground(self, x, y, color=C['gnd']):
        self.line([(x, y), (x, y + 10)], color)
        for i, hw in enumerate([14, 9, 4]):
            self.line([(x - hw, y + 10 + i*5), (x + hw, y + 10 + i*5)], color, 2.4)

    def resistor(self, x, y1, y2=None, label="", horizontal=False, color=C['wire'], lside='right'):
        """vertical from (x,y1) to (x,y2) or horizontal from (x,y1) to (y2,y1) when horizontal=True"""
        if not horizontal:
            m = (y1 + y2)/2
            self.line([(x, y1), (x, m - 20)], color)
            self.line([(x, m + 20), (x, y2)], color)
            self.add(f'<rect x="{x-8}" y="{m-20}" width="16" height="40" fill="white" stroke="{color}" stroke-width="2.4"/>')
            if label:
                if lside == 'right':
                    self.text(x + 14, m + 5, label, 14)
                else:
                    self.text(x - 14, m + 5, label, 14, anchor='end')
        else:
            x1, x2, yy = x, y2, y1
            m = (x1 + x2)/2
            self.line([(x1, yy), (m - 20, yy)], color)
            self.line([(m + 20, yy), (x2, yy)], color)
            self.add(f'<rect x="{m-20}" y="{yy-8}" width="40" height="16" fill="white" stroke="{color}" stroke-width="2.4"/>')
            if label:
                self.text(m, yy - 14, label, 14, anchor='middle')

    def cap_v(self, x, y1, y2, label="", color=C['wire']):
        m = (y1 + y2)/2
        self.line([(x, y1), (x, m - 5)], color)
        self.line([(x, m + 5), (x, y2)], color)
        self.line([(x - 14, m - 5), (x + 14, m - 5)], color, 3)
        self.line([(x - 14, m + 5), (x + 14, m + 5)], color, 3)
        if label:
            self.text(x + 20, m + 5, label, 14)

    def cap_h(self, x1, x2, y, label="", color=C['wire']):
        m = (x1 + x2)/2
        self.line([(x1, y), (m - 5, y)], color)
        self.line([(m + 5, y), (x2, y)], color)
        self.line([(m - 5, y - 14), (m - 5, y + 14)], color, 3)
        self.line([(m + 5, y - 14), (m + 5, y + 14)], color, 3)
        if label:
            self.text(m, y - 20, label, 14, anchor='middle')

    def schottky(self, x1, x2, y, label="", color=C['wire']):
        m = (x1 + x2)/2
        self.line([(x1, y), (m - 12, y)], color)
        self.line([(m + 12, y), (x2, y)], color)
        self.add(f'<polygon points="{m-12},{y-12} {m-12},{y+12} {m+10},{y}" fill="{color}" stroke="{color}" stroke-width="2"/>')
        self.line([(m + 16, y - 16), (m + 16, y - 12), (m + 10, y - 12), (m + 10, y + 12), (m + 4, y + 12), (m + 4, y + 16)], color, 2.6)
        if label:
            self.text(m, y - 22, label, 14, anchor='middle', color=color)

    def cell(self, x, y1, y2, label=""):
        m = (y1 + y2)/2
        self.line([(x, y1), (x, m - 6)])
        self.line([(x, m + 6), (x, y2)])
        self.line([(x - 22, m - 6), (x + 22, m - 6)], w=3)
        self.line([(x - 11, m + 6), (x + 11, m + 6)], w=6)
        self.text(x - 30, m - 10, "+", 16, anchor='middle')
        if label:
            self.text(x + 28, m + 5, label, 14)

    def pfet(self, x, y, label=""):
        """P-MOSFET: gate terminal at (x-45,y); source top at (x+15,y-45); drain bottom at (x+15,y+45)"""
        c = C['wire']
        self.line([(x - 45, y), (x - 14, y)])
        self.line([(x - 14, y - 22), (x - 14, y + 22)], w=3)
        for yy in (y - 18, y, y + 18):
            self.line([(x - 6, yy - 7), (x - 6, yy + 7)], w=3)
        self.line([(x - 6, y - 18), (x + 15, y - 18), (x + 15, y - 45)])
        self.line([(x - 6, y + 18), (x + 15, y + 18), (x + 15, y + 45)])
        self.line([(x - 6, y), (x + 15, y), (x + 15, y - 18)])
        # arrow pointing out of channel (P-type)
        self.add(f'<polygon points="{x+8},{y} {x-1},{y-6} {x-1},{y+6}" fill="{c}"/>')
        self.text(x + 22, y - 30, "S", 13, color='#666')
        self.text(x + 22, y + 40, "D", 13, color='#666')
        self.text(x - 40, y - 8, "G", 13, color='#666')
        if label:
            self.text(x + 40, y - 2, label, 14)

    def tag(self, x, y, s, color, direction='right', size=14):
        """net label pill; (x,y) = connection point"""
        w = 10 + 8.2*len(s)*size/14
        h = 24
        if direction == 'right':
            pts = [(x, y), (x + 12, y - h/2), (x + 12 + w, y - h/2), (x + 12 + w, y + h/2), (x + 12, y + h/2)]
            tx = x + 12 + w/2
        else:
            pts = [(x, y), (x - 12, y - h/2), (x - 12 - w, y - h/2), (x - 12 - w, y + h/2), (x - 12, y + h/2)]
            tx = x - 12 - w/2
        p = " ".join(f"{a},{b}" for a, b in pts)
        self.add(f'<polygon points="{p}" fill="{color}" fill-opacity="0.12" stroke="{color}" stroke-width="2"/>')
        self.add(f'<text x="{tx}" y="{y+5}" font-size="{size}" fill="{color}" text-anchor="middle" font-weight="bold">{escape(s)}</text>')

    def pill(self, x, y, s, color, size=13):
        """label pill centred at x (left edge = x) for power pins"""
        w = 8 + 8*len(s)*size/14
        self.add(f'<rect x="{x}" y="{y-11}" width="{w}" height="22" rx="11" fill="{color}" fill-opacity="0.13" stroke="{color}" stroke-width="1.8"/>')
        self.add(f'<text x="{x+w/2}" y="{y+5}" font-size="{size}" fill="{color}" text-anchor="middle" font-weight="bold">{escape(s)}</text>')
        return x + w
