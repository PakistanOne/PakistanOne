from pathlib import Path
from xml.sax.saxutils import escape

from PIL import Image, ImageDraw, ImageFont


OUT_DIR = Path(__file__).resolve().parent
PNG_PATH = OUT_DIR / "pakistanone-generic-architecture.png"
SVG_PATH = OUT_DIR / "pakistanone-generic-architecture.svg"

W, H = 3000, 1900
BLACK = "#111111"
WHITE = "#ffffff"
LIGHT = "#f5f5f5"
MID = "#dddddd"


def font(size, bold=False):
    name = "arialbd.ttf" if bold else "arial.ttf"
    return ImageFont.truetype(str(Path("C:/Windows/Fonts") / name), size)


F_TITLE = font(58, True)
F_SUBTITLE = font(27)
F_LAYER = font(31, True)
F_BOX = font(29, True)
F_SMALL = font(23)
F_TINY = font(20)


img = Image.new("RGB", (W, H), WHITE)
draw = ImageDraw.Draw(img)
svg = [
    f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">',
    '<rect width="100%" height="100%" fill="white"/>',
    '<defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto"><path d="M 0 0 L 10 5 L 0 10 z" fill="#111"/></marker></defs>',
    '<style>text{font-family:Arial,sans-serif;fill:#111}.title{font-size:58px;font-weight:700}.subtitle{font-size:27px}.layer{font-size:31px;font-weight:700}.box{font-size:29px;font-weight:700}.small{font-size:23px}.tiny{font-size:20px}</style>',
]


def text_center(x, y, value, fnt, cls="small"):
    box = draw.textbbox((0, 0), value, font=fnt)
    tw = box[2] - box[0]
    th = box[3] - box[1]
    draw.text((x - tw / 2, y - th / 2), value, fill=BLACK, font=fnt)
    svg.append(f'<text x="{x}" y="{y}" text-anchor="middle" dominant-baseline="middle" class="{cls}">{escape(value)}</text>')


def text_left(x, y, value, fnt, cls="small"):
    draw.text((x, y), value, fill=BLACK, font=fnt)
    svg.append(f'<text x="{x}" y="{y + fnt.size}" class="{cls}">{escape(value)}</text>')


def dashed_line(points, width=4, dash=18, gap=12):
    for (x1, y1), (x2, y2) in zip(points, points[1:]):
        length = abs(x2 - x1) + abs(y2 - y1)
        if length == 0:
            continue
        horizontal = y1 == y2
        position = 0
        while position < length:
            end = min(position + dash, length)
            if horizontal:
                direction = 1 if x2 >= x1 else -1
                draw.line((x1 + position * direction, y1, x1 + end * direction, y1), fill=BLACK, width=width)
            else:
                direction = 1 if y2 >= y1 else -1
                draw.line((x1, y1 + position * direction, x1, y1 + end * direction), fill=BLACK, width=width)
            position += dash + gap
    svg_points = " ".join(f"{x},{y}" for x, y in points)
    svg.append(f'<polyline points="{svg_points}" fill="none" stroke="#111" stroke-width="{width}" stroke-dasharray="{dash} {gap}"/>')


def rounded_box(x, y, w, h, title, subtitle="", dashed=False, fill=WHITE, radius=16):
    draw.rounded_rectangle((x, y, x + w, y + h), radius=radius, fill=fill, outline=BLACK, width=4)
    if dashed:
        draw.rounded_rectangle((x + 2, y + 2, x + w - 2, y + h - 2), radius=radius, fill=fill, outline=WHITE, width=7)
        dashed_line([(x + radius, y), (x + w - radius, y)])
        dashed_line([(x + w, y + radius), (x + w, y + h - radius)])
        dashed_line([(x + w - radius, y + h), (x + radius, y + h)])
        dashed_line([(x, y + h - radius), (x, y + radius)])
    dash_attr = ' stroke-dasharray="18 12"' if dashed else ""
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" fill="{fill}" stroke="#111" stroke-width="4"{dash_attr}/>')
    text_center(x + w / 2, y + h / 2 - (16 if subtitle else 0), title, F_BOX, "box")
    if subtitle:
        text_center(x + w / 2, y + h / 2 + 30, subtitle, F_SMALL, "small")


def layer_box(x, y, w, h, title):
    draw.rounded_rectangle((x, y, x + w, y + h), radius=18, fill=WHITE, outline=BLACK, width=4)
    draw.rectangle((x, y, x + w, y + 58), fill=LIGHT, outline=BLACK, width=4)
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="18" fill="white" stroke="#111" stroke-width="4"/>')
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="58" fill="{LIGHT}" stroke="#111" stroke-width="4"/>')
    text_left(x + 22, y + 7, title, F_LAYER, "layer")


def arrow(points, dashed=False, label=None, label_pos=None):
    if dashed:
        dashed_line(points)
    else:
        draw.line(points, fill=BLACK, width=5, joint="curve")
        svg_points = " ".join(f"{x},{y}" for x, y in points)
        svg.append(f'<polyline points="{svg_points}" fill="none" stroke="#111" stroke-width="5"/>')
    (x1, y1), (x2, y2) = points[-2], points[-1]
    if x2 == x1:
        tip = [(x2, y2), (x2 - 13, y2 - 22 if y2 > y1 else y2 + 22), (x2 + 13, y2 - 22 if y2 > y1 else y2 + 22)]
    else:
        tip = [(x2, y2), (x2 - 22 if x2 > x1 else x2 + 22, y2 - 13), (x2 - 22 if x2 > x1 else x2 + 22, y2 + 13)]
    draw.polygon(tip, fill=BLACK)
    svg.append(f'<polygon points="{" ".join(f"{x},{y}" for x,y in tip)}" fill="#111"/>')
    if label and label_pos:
        lx, ly = label_pos
        bbox = draw.textbbox((0, 0), label, font=F_TINY)
        pad = 8
        draw.rectangle((lx - (bbox[2]-bbox[0])/2 - pad, ly - 17, lx + (bbox[2]-bbox[0])/2 + pad, ly + 17), fill=WHITE)
        text_center(lx, ly, label, F_TINY, "tiny")


def cylinder(x, y, w, h, title, subtitle=""):
    top_h = 26
    draw.rectangle((x, y + top_h / 2, x + w, y + h - top_h / 2), fill=WHITE, outline=BLACK, width=4)
    draw.ellipse((x, y, x + w, y + top_h), fill=WHITE, outline=BLACK, width=4)
    draw.arc((x, y + h - top_h, x + w, y + h), 0, 180, fill=BLACK, width=4)
    svg.append(f'<path d="M{x},{y+top_h/2} V{y+h-top_h/2} A{w/2},{top_h/2} 0 0 0 {x+w},{y+h-top_h/2} V{y+top_h/2}" fill="white" stroke="#111" stroke-width="4"/>')
    svg.append(f'<ellipse cx="{x+w/2}" cy="{y+top_h/2}" rx="{w/2}" ry="{top_h/2}" fill="white" stroke="#111" stroke-width="4"/>')
    text_center(x + w / 2, y + h / 2 - 8, title, F_SMALL, "small")
    if subtitle:
        text_center(x + w / 2, y + h / 2 + 24, subtitle, F_TINY, "tiny")


def actor(x, y, label):
    draw.ellipse((x - 20, y - 70, x + 20, y - 30), outline=BLACK, width=5)
    draw.line((x, y - 30, x, y + 35), fill=BLACK, width=5)
    draw.line((x - 38, y - 5, x + 38, y - 5), fill=BLACK, width=5)
    draw.line((x, y + 35, x - 34, y + 82), fill=BLACK, width=5)
    draw.line((x, y + 35, x + 34, y + 82), fill=BLACK, width=5)
    svg.append(f'<g fill="none" stroke="#111" stroke-width="5"><circle cx="{x}" cy="{y-50}" r="20"/><line x1="{x}" y1="{y-30}" x2="{x}" y2="{y+35}"/><line x1="{x-38}" y1="{y-5}" x2="{x+38}" y2="{y-5}"/><line x1="{x}" y1="{y+35}" x2="{x-34}" y2="{y+82}"/><line x1="{x}" y1="{y+35}" x2="{x+34}" y2="{y+82}"/></g>')
    text_center(x, y + 118, label, F_BOX, "box")


# Header
text_center(W / 2, 62, "PakistanOne — Generic Microservices Architecture", F_TITLE, "title")
text_center(W / 2, 118, "Unified Flutter application with an API Gateway and independently owned service data", F_SUBTITLE, "subtitle")

# User and access layer
actor(145, 220, "Citizen")
rounded_box(330, 155, 520, 150, "PakistanOne Mobile App", "Flutter • Feature-based modules", fill=LIGHT)
rounded_box(1100, 155, 620, 150, "API Gateway", "Single client-facing entry point", fill=LIGHT)
arrow([(210, 220), (330, 220)])
arrow([(850, 230), (1100, 230)], label="HTTPS / REST", label_pos=(975, 205))

# Main layers
layer_box(250, 380, 2100, 750, "Microservices Layer")
layer_box(2440, 380, 480, 750, "External Systems")
layer_box(250, 1220, 2670, 500, "Service-Owned Data and Storage")

# Services
rounded_box(340, 470, 400, 155, "Authentication Service", "Implemented • Node/Express")
rounded_box(820, 470, 400, 155, "E-Identity Service", "Implemented • Node/Express")
rounded_box(1300, 470, 400, 155, "Government Service", "Implemented • Node/Express")
rounded_box(1780, 470, 400, 155, "Education Service", "Implemented • Node/Express")

rounded_box(340, 760, 400, 155, "Health Service", "In development • Independent service", dashed=True)
rounded_box(820, 760, 400, 155, "Islamic Services", "In development • Independent service", dashed=True)
rounded_box(1300, 760, 400, 155, "AI Classification Service", "Implemented • Python/FastAPI")
rounded_box(1780, 760, 400, 155, "Future Modules", "Bills • Transport • Tourism • More", dashed=True)

# Gateway fan-out bus for implemented client-facing services
arrow([(1410, 305), (1410, 350), (540, 350), (540, 470)])
arrow([(1410, 350), (1020, 350), (1020, 470)])
arrow([(1410, 350), (1500, 350), (1500, 470)])
arrow([(1410, 350), (1980, 350), (1980, 470)])

# Direct service-to-service calls
arrow([(1500, 625), (1500, 682), (1020, 682), (1020, 625)], label="Identity and consent validation", label_pos=(1260, 662))
arrow([(1500, 625), (1500, 760)], label="Intent classification", label_pos=(1585, 692))

# External systems
rounded_box(2510, 455, 340, 105, "Google OAuth / Email")
rounded_box(2510, 585, 340, 105, "Cloudinary Storage")
rounded_box(2510, 715, 340, 105, "DGIP / Official Portals")
rounded_box(2510, 845, 340, 105, "Maps / Location")
rounded_box(2510, 975, 340, 105, "Education Data Sources")

# A single integration connector keeps the generic diagram readable; the
# panel lists the concrete external platforms used by the services.
arrow([(2350, 1040), (2440, 1040)], label="External integrations", label_pos=(2395, 1008))

# Data stores
cylinder(365, 1320, 350, 165, "Authentication DB", "MongoDB")
cylinder(845, 1320, 350, 165, "E-Identity DB", "MongoDB")
cylinder(1325, 1320, 350, 165, "Government DB", "MongoDB")
cylinder(1805, 1320, 350, 165, "Education DB", "MongoDB")

rounded_box(2260, 1320, 430, 135, "AI Model Artifacts", "Classifier + vectorizer files")
rounded_box(365, 1535, 350, 125, "Health Database", "Separate MongoDB • In development", dashed=True)
rounded_box(845, 1535, 350, 125, "Islamic Database", "Separate MongoDB • In development", dashed=True)
rounded_box(1300, 1535, 1390, 125, "Future modules follow the same microservice rule", "Independent service process + independently owned database", dashed=True)

arrow([(540, 625), (285, 625), (285, 1175), (540, 1175), (540, 1320)])
arrow([(1020, 625), (780, 625), (780, 1175), (1020, 1175), (1020, 1320)])
arrow([(1500, 625), (1740, 625), (1740, 1175), (1500, 1175), (1500, 1320)])
arrow([(1980, 625), (2285, 625), (2285, 1175), (1980, 1175), (1980, 1320)])
arrow([(1500, 915), (1260, 915), (1260, 1140), (2475, 1140), (2475, 1320)])
arrow([(540, 915), (220, 915), (220, 1597), (365, 1597)], dashed=True)
arrow([(1020, 915), (740, 915), (740, 1597), (845, 1597)], dashed=True)

# Footer notes and legend
text_left(270, 1760, "Architecture rules: Client traffic enters through the API Gateway • Services communicate directly over internal REST • JWT is propagated between services • No shared collections", F_SMALL, "small")
draw.line((265, 1830, 345, 1830), fill=BLACK, width=5)
svg.append('<line x1="265" y1="1830" x2="345" y2="1830" stroke="#111" stroke-width="5"/>')
text_left(360, 1807, "Implemented", F_SMALL, "small")
dashed_line([(575, 1830), (655, 1830)])
text_left(670, 1807, "In development / planned", F_SMALL, "small")

img.save(PNG_PATH, dpi=(300, 300))
svg.append("</svg>")
SVG_PATH.write_text("\n".join(svg), encoding="utf-8")
print(PNG_PATH)
print(SVG_PATH)
