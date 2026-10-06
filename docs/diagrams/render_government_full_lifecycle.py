"""Create one complete government application state diagram in PNG and draw.io."""

from pathlib import Path
from xml.etree import ElementTree as ET

from PIL import Image, ImageDraw, ImageFont


HERE = Path(__file__).parent
PNG = HERE / "government-application-state-transition.png"
DRAWIO = HERE / "government-application-state-transition.drawio"
W, H = 3600, 1700
im = Image.new("RGB", (W, H), "white")
d = ImageDraw.Draw(im)


def font(size, bold=False):
    name = "arialbd.ttf" if bold else "arial.ttf"
    return ImageFont.truetype(f"C:/Windows/Fonts/{name}", size)


def label(x, y, value, size=31, bold=False):
    d.text((x, y), value, font=font(size, bold), anchor="mm", fill="black")


def state(x1, y1, x2, y2, value, size=34):
    d.rounded_rectangle((x1, y1, x2, y2), radius=25, outline="black", width=5)
    label((x1 + x2) / 2, (y1 + y2) / 2, value, size, True)


def arrow(points, width=5):
    d.line(points, fill="black", width=width, joint="curve")
    (x1, y1), (x2, y2) = points[-2:]
    if x2 > x1:
        head = [(x2, y2), (x2 - 22, y2 - 13), (x2 - 22, y2 + 13)]
    elif x2 < x1:
        head = [(x2, y2), (x2 + 22, y2 - 13), (x2 + 22, y2 + 13)]
    elif y2 > y1:
        head = [(x2, y2), (x2 - 13, y2 - 22), (x2 + 13, y2 - 22)]
    else:
        head = [(x2, y2), (x2 - 13, y2 + 22), (x2 + 13, y2 + 22)]
    d.polygon(head, fill="black")


label(W / 2, 78, "Government Application State Transition Diagram", 58, True)
label(W / 2, 142, "PakistanOne Government Module — complete application lifecycle", 32)
label(1800, 245, "APPLICATION PREPARATION", 28, True)

# First row: the actual preparation steps in the application.
d.ellipse((78, 378, 132, 432), fill="black")
top = [
    (230, 340, 650, 470, "Eligibility"),
    (790, 340, 1210, 470, "Documents"),
    (1350, 340, 1810, 470, "Application Details"),
    (1950, 340, 2390, 470, "Application Review"),
    (2530, 340, 3000, 470, "Application Prepared"),
]
for x1, y1, x2, y2, value in top:
    state(x1, y1, x2, y2, value)
for start, end in [(132, 230), (650, 790), (1210, 1350), (1810, 1950), (2390, 2530)]:
    arrow([(start, 405), (end, 405)])
label(720, 320, "[eligible]", 25)
label(1280, 320, "[documents ready]", 25)
label(1880, 320, "[details complete]", 25)
label(2460, 320, "Confirm", 25)

# Second row runs right-to-left after the prepared record is submitted.
state(2600, 760, 3070, 890, "Submitted to Authority", 32)
state(1930, 760, 2400, 890, "Under Review")
d.polygon([(1650, 825), (1740, 735), (1830, 825), (1740, 915)], outline="black", fill="white", width=5)
label(1740, 825, "Decision", 28, True)
arrow([(2765, 470), (2765, 760)])
label(2945, 625, "Submit application", 27)
arrow([(2600, 825), (2400, 825)])
arrow([(1930, 825), (1830, 825)])

# Only one decision outcome is taken for a given application.
state(1200, 570, 1530, 690, "Approved")
state(650, 570, 1080, 690, "Service Completed", 32)
state(1200, 1010, 1530, 1130, "Rejected")
arrow([(1680, 765), (1530, 630)])
arrow([(1200, 630), (1080, 630)])
arrow([(1680, 885), (1530, 1070)])
label(1635, 700, "[approved]", 27)
label(1565, 1000, "[rejected]", 27)

# Both terminal outcomes feed a visible UML final pseudostate.
arrow([(650, 630), (390, 630), (390, 795)])
arrow([(1200, 1070), (390, 1070), (390, 855)])
d.ellipse((360, 795, 420, 855), outline="black", fill="white", width=5)
d.ellipse((373, 808, 407, 842), fill="black")
label(290, 825, "Final", 27)

# The reviewing authority may request additional information and resume review.
state(1940, 1050, 2390, 1170, "More Information Needed", 27)
arrow([(2040, 890), (2040, 1050)])
arrow([(2280, 1050), (2280, 890)])
label(1835, 970, "request details", 25)
label(2485, 970, "details supplied", 25)

d.rounded_rectangle((190, 1370, 3410, 1560), radius=16, outline="black", width=3)
label(1800, 1420, "Scope note", 31, True)
label(1800, 1475, "PakistanOne currently saves Application Prepared with a tracking ID.", 30)
label(1800, 1520, "Submission and authority-side review, decisions, and completion show the intended real-world lifecycle.", 28)
im.save(PNG, dpi=(300, 300))

# Matching, editable diagrams.net document.
mxfile = ET.Element("mxfile", host="app.diagrams.net", type="device")
diagram = ET.SubElement(mxfile, "diagram", id="government-full-lifecycle", name="Government Application Lifecycle")
model = ET.SubElement(diagram, "mxGraphModel", dx=str(W), dy=str(H), grid="1", gridSize="10", page="1", pageWidth=str(W), pageHeight=str(H))
root = ET.SubElement(model, "root")
ET.SubElement(root, "mxCell", id="0")
ET.SubElement(root, "mxCell", id="1", parent="0")


def vertex(ident, value, x, y, w, h, style):
    cell = ET.SubElement(root, "mxCell", id=ident, value=value, style=style, vertex="1", parent="1")
    ET.SubElement(cell, "mxGeometry", x=str(x), y=str(y), width=str(w), height=str(h), **{"as": "geometry"})


def edge(ident, source, target, value="", waypoints=()):
    style = "edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;endArrow=block;endFill=1;strokeColor=#000000;strokeWidth=3;fontSize=25;"
    cell = ET.SubElement(root, "mxCell", id=ident, value=value, style=style, edge="1", parent="1", source=source, target=target)
    geo = ET.SubElement(cell, "mxGeometry", relative="1", **{"as": "geometry"})
    if waypoints:
        arr = ET.SubElement(geo, "Array", **{"as": "points"})
        for x, y in waypoints:
            ET.SubElement(arr, "mxPoint", x=str(x), y=str(y))


text = "text;html=1;align=center;verticalAlign=middle;whiteSpace=wrap;strokeColor=none;fillColor=none;fontColor=#000000;"
box = "rounded=1;arcSize=18;whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;strokeWidth=3;fontSize=31;fontStyle=1;"
vertex("title", "Government Application State Transition Diagram", 500, 45, 2600, 70, text + "fontSize=51;fontStyle=1;")
vertex("subtitle", "PakistanOne Government Module — complete application lifecycle", 700, 115, 2200, 45, text + "fontSize=30;")
vertex("section1", "APPLICATION PREPARATION", 1200, 220, 1200, 50, text + "fontSize=26;fontStyle=1;")
vertex("initial", "", 78, 378, 54, 54, "ellipse;fillColor=#000000;strokeColor=#000000;")
for ident, value, x, y, w, h in [
    ("eligibility", "Eligibility", 230, 340, 420, 130),
    ("documents", "Documents", 790, 340, 420, 130),
    ("details", "Application Details", 1350, 340, 460, 130),
    ("form_review", "Application Review", 1950, 340, 440, 130),
    ("prepared", "Application Prepared", 2530, 340, 470, 130),
    ("submitted", "Submitted to Authority", 2600, 760, 470, 130),
    ("authority_review", "Under Review", 1930, 760, 470, 130),
    ("approved", "Approved", 1200, 570, 330, 120),
    ("completed", "Service Completed", 650, 570, 430, 120),
    ("rejected", "Rejected", 1200, 1010, 330, 120),
    ("information", "More Information Needed", 1940, 1050, 450, 120),
]:
    vertex(ident, value, x, y, w, h, box)
vertex("decision", "Decision", 1650, 735, 180, 180, "rhombus;whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;strokeWidth=3;fontSize=27;")
vertex("final_outer", "", 360, 795, 60, 60, "ellipse;fillColor=#FFFFFF;strokeColor=#000000;strokeWidth=3;")
vertex("final_inner", "", 373, 808, 34, 34, "ellipse;fillColor=#000000;strokeColor=#000000;")
vertex("final_label", "Final", 235, 800, 105, 50, text + "fontSize=26;")
vertex("note", "Scope note: PakistanOne currently saves Application Prepared with a tracking ID. Submission and authority-side review, decisions, and completion show the intended real-world lifecycle.", 190, 1370, 3220, 190, "rounded=1;whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;strokeWidth=2;fontSize=27;spacing=25;")
edge("e1", "initial", "eligibility")
edge("e2", "eligibility", "documents", "[eligible]")
edge("e3", "documents", "details", "[documents ready]")
edge("e4", "details", "form_review", "[details complete]")
edge("e5", "form_review", "prepared", "Confirm")
edge("e6", "prepared", "submitted", "Submit application")
edge("e7", "submitted", "authority_review")
edge("e8", "authority_review", "decision")
edge("e9", "decision", "approved", "[approved]")
edge("e10", "approved", "completed")
edge("e11", "decision", "rejected", "[rejected]")
edge("e12", "completed", "final_outer", waypoints=((390, 630),))
edge("e13", "rejected", "final_outer", waypoints=((390, 1070),))
edge("e14", "authority_review", "information", "request details", waypoints=((2040, 970),))
edge("e15", "information", "authority_review", "details supplied", waypoints=((2280, 970),))

ET.indent(mxfile, space="  ")
ET.ElementTree(mxfile).write(DRAWIO, encoding="utf-8", xml_declaration=True)
print(PNG)
print(DRAWIO)
