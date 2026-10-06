"""Render the revised Pakistan One project Gantt chart as a report-ready PNG."""

from datetime import date
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


OUT = Path(__file__).parent / "pakistanone-updated-gantt-2026.png"
W, H = 3200, 1700
NAVY = "#0B2344"
NAVY2 = "#153B68"
INK = "#182A3D"
GRID = "#D8E0E8"
MUTED = "#52657A"
GREEN = "#238467"
BLUE = "#246AB0"
PURPLE = "#7854A4"
TEAL = "#168F9B"
ORANGE = "#D87527"
RED = "#B7484D"
GOLD = "#E8B74D"

im = Image.new("RGB", (W, H), "white")
d = ImageDraw.Draw(im)


def f(size, bold=False):
    name = "arialbd.ttf" if bold else "arial.ttf"
    return ImageFont.truetype(f"C:/Windows/Fonts/{name}", size)


def txt(x, y, value, size=31, color=INK, bold=False, anchor="lm"):
    d.text((x, y), value, font=f(size, bold), fill=color, anchor=anchor)


def rounded(box, fill, outline=None, radius=16, width=2):
    d.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


L, X0, X1 = 64, 820, 3136
START, END = date(2026, 8, 1), date(2026, 12, 7)
TOTAL = (END - START).days + 1


def x(day):
    return X0 + round((day - START).days / TOTAL * (X1 - X0))


def bar(start, end, y, color):
    a, b = x(start), x(end) + 13
    rounded((a, y + 19, b, y + 58), color, radius=10, width=0)


# Title and deliberately undated completed milestone.
d.rectangle((0, 0, W, 125), fill=NAVY)
txt(W // 2, 63, "Pakistan One — Updated Development Gantt Chart", 63, "white", True, "mm")
rounded((L, 150, X1, 239), "#EAF3EF", "#B8D6C8", 14, 2)
rounded((83, 169, 685, 220), GREEN, radius=10, width=0)
txt(384, 194, "30% PRESENTATION COMPLETED", 28, "white", True, "mm")
txt(723, 194, "Planning • SRS/SDD • UI/UX • Authentication • Dashboard • Education", 30, INK)

# Timeline header and grid.
d.rectangle((L, 273, X1, 387), fill=NAVY2)
txt(100, 328, "Phase / Task", 34, "white", True)
txt(100, 365, "All team members unless assigned separately", 22, "#DCE8F5")
d.line((X0, 273, X0, 1503), fill="#9DB3C9", width=3)

months = [
    ("AUGUST", date(2026, 8, 1), date(2026, 9, 1)),
    ("SEPTEMBER", date(2026, 9, 1), date(2026, 10, 1)),
    ("OCTOBER", date(2026, 10, 1), date(2026, 11, 1)),
    ("NOVEMBER", date(2026, 11, 1), date(2026, 12, 1)),
    ("DECEMBER", date(2026, 12, 1), date(2026, 12, 8)),
]
for name, a, b in months:
    xa, xb = x(a), x(b)
    d.line((xa, 273, xa, 1503), fill="#A9BACB", width=3)
    month_label = "DEC" if name == "DECEMBER" else f"{name} 2026"
    txt((xa + xb) // 2, 308, month_label, 23 if name == "DECEMBER" else 29, "white", True, "mm")
    if b <= END:
        d.line((xb, 273, xb, 1503), fill="#A9BACB", width=3)

for day in [date(2026, 8, 15), date(2026, 9, 15), date(2026, 10, 15), date(2026, 11, 15)]:
    xx = x(day)
    d.line((xx, 387, xx, 1503), fill=GRID, width=2)
    txt(xx + 11, 361, "15", 23, "#DAE7F4")

milestone_x = x(date(2026, 10, 7))
d.line((milestone_x, 387, milestone_x, 1503), fill="#C97B7E", width=3)
txt(milestone_x + 12, 361, "7 Oct", 23, "#FFF1F1")

dec_x = x(date(2026, 12, 1))
d.rectangle((dec_x, 387, X1, 1503), fill="#FFF9E7")
d.line((dec_x, 387, dec_x, 1503), fill="#E4C66A", width=3)

Y0, RH = 400, 74
rows = [
    ("phase", "PHASE 2 — 60% PRESENTATION", None, None, None),
    ("task", "Government Services Module", date(2026, 8, 3), date(2026, 10, 6), BLUE),
    ("task", "Islamic Services Module", date(2026, 8, 10), date(2026, 10, 6), GREEN),
    ("task", "Health Services Module", date(2026, 8, 17), date(2026, 10, 6), PURPLE),
    ("task", "Module Integration & Testing", date(2026, 9, 14), date(2026, 10, 6), TEAL),
    ("milestone", "60% Presentation — 7 October", date(2026, 10, 7), None, RED),
    ("phase", "PHASE 3 — 100% COMPLETION", None, None, None),
    ("task", "Daily Life & Services Module", date(2026, 10, 8), date(2026, 11, 20), ORANGE),
    ("task", "Bills Payment Module", date(2026, 10, 12), date(2026, 11, 24), BLUE),
    ("task", "Alerts & Real Estate Module", date(2026, 10, 15), date(2026, 11, 28), PURPLE),
    ("task", "Full System Integration", date(2026, 11, 2), date(2026, 12, 3), GREEN),
    ("task", "System Testing & Bug Fixes", date(2026, 11, 9), date(2026, 12, 4), TEAL),
    ("task", "Real Deployment", date(2026, 11, 23), date(2026, 12, 5), RED),
    ("task", "Documentation & Final Checks", date(2026, 10, 26), date(2026, 12, 5), "#8A6A35"),
    ("window", "100% Presentation — first week of December", date(2026, 12, 1), date(2026, 12, 7), GOLD),
]

for i, (kind, name, start, end, color) in enumerate(rows):
    y = Y0 + i * RH
    if kind == "phase":
        d.rectangle((L, y, X1, y + RH), fill="#DCE8F4")
        txt(98, y + 38, name, 31, NAVY, True)
    else:
        if i % 2 == 0:
            d.rectangle((L, y, X0, y + RH), fill="#F7F9FC")
        d.line((L, y + RH, X1, y + RH), fill=GRID, width=2)
        txt(99, y + 38, name, 29 if len(name) < 37 else 27, INK, kind in {"milestone", "window"})
        if kind == "task":
            bar(start, end, y, color)
        elif kind == "milestone":
            cx, cy = x(start), y + 38
            d.polygon([(cx, cy - 26), (cx + 8, cy - 8), (cx + 28, cy - 7),
                       (cx + 12, cy + 5), (cx + 17, cy + 27), (cx, cy + 14),
                       (cx - 17, cy + 27), (cx - 12, cy + 5), (cx - 28, cy - 7),
                       (cx - 8, cy - 8)], fill=RED)
        else:
            a, b = x(start), X1 - 8
            rounded((a + 6, y + 16, b, y + 59), GOLD, radius=8, width=0)
            txt((a + b) // 2, y + 38, "1–7 DEC", 23, NAVY, True, "mm")

d.rectangle((L, 387, X1, Y0 + len(rows) * RH), outline="#B8C6D4", width=3)

txt(83, 1560, "Schedule note", 29, NAVY, True)
txt(83, 1604, "Module work windows are planning estimates. The 60% presentation is on 7 October 2026;", 27, MUTED)
txt(83, 1640, "the 100% presentation is planned for the first week of December 2026 (exact day not specified).", 27, MUTED)

im.save(OUT, dpi=(300, 300))
print(OUT)
