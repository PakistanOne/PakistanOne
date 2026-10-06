"""Render the proposed government application lifecycle as PNG and draw.io."""

from pathlib import Path
from xml.etree import ElementTree as ET

from PIL import Image, ImageDraw, ImageFont


HERE = Path(__file__).parent
PNG = HERE / "government-application-state-transition.png"
DRAWIO = HERE / "government-application-state-transition.drawio"
W, H = 3000, 1400
im = Image.new("RGB", (W, H), "white")
d = ImageDraw.Draw(im)


def font(size, bold=False):
    name = "arialbd.ttf" if bold else "arial.ttf"
    return ImageFont.truetype(f"C:/Windows/Fonts/{name}", size)


def label(x, y, s, size=31, bold=False):
    d.text((x, y), s, font=font(size, bold), anchor="mm", fill="black")


def line(points, width=5, arrow=True):
    d.line(points, fill="black", width=width, joint="curve")
    if arrow:
        x1, y1 = points[-2]
        x2, y2 = points[-1]
        if x2 > x1:
            head = [(x2, y2), (x2 - 22, y2 - 13), (x2 - 22, y2 + 13)]
        elif x2 < x1:
            head = [(x2, y2), (x2 + 22, y2 - 13), (x2 + 22, y2 + 13)]
        elif y2 > y1:
            head = [(x2, y2), (x2 - 13, y2 - 22), (x2 + 13, y2 - 22)]
        else:
            head = [(x2, y2), (x2 - 13, y2 + 22), (x2 + 13, y2 + 22)]
        d.polygon(head, fill="black")


def state(box, title, size=34):
    x1, y1, x2, y2 = box
    d.rounded_rectangle(box, radius=25, outline="black", width=5)
    label((x1 + x2) / 2, (y1 + y2) / 2, title, size, True)


label(W / 2, 78, "Government Application State Transition Diagram", 55, True)
label(W / 2, 140, "PakistanOne Government Module — proposed real-world lifecycle", 31)

# UML initial pseudostate and main path.
d.ellipse((75, 433, 129, 487), fill="black")
state((240, 395, 620, 525), "Application Prepared")
state((750, 395, 1140, 525), "Submitted to Authority")
state((1270, 395, 1620, 525), "Under Review")
d.polygon([(1810, 460), (1890, 380), (1970, 460), (1890, 540)], outline="black", fill="white", width=5)
label(1890, 460, "Decision", 27, True)

line([(129, 460), (240, 460)])
line([(620, 460), (750, 460)])
line([(1140, 460), (1270, 460)])
line([(1620, 460), (1810, 460)])
label(685, 408, "Submit", 27)
label(1205, 408, "Receive", 27)

# Approval and rejection are alternative outcomes, not simultaneous states.
state((2070, 220, 2400, 340), "Approved")
state((2505, 220, 2840, 340), "Service Completed")
state((2070, 610, 2400, 730), "Rejected")
line([(1935, 415), (2070, 280)])
line([(2400, 280), (2505, 280)])
line([(1935, 505), (2070, 670)])
label(2010, 300, "[approved]", 29)
label(2015, 575, "[rejected]", 29)

# Both outcomes reach one explicit UML final state (the closing bullseye).
line([(2840, 280), (2900, 280), (2900, 430)])
line([(2400, 670), (2900, 670), (2900, 490)])
d.ellipse((2870, 430, 2930, 490), outline="black", width=5, fill="white")
d.ellipse((2883, 443, 2917, 477), fill="black")
label(2780, 565, "Final", 26)

# A request for more information may return the application to review.
state((1270, 790, 1620, 920), "More Information Needed", 26)
line([(1365, 525), (1365, 790)])
line([(1525, 790), (1525, 525)])
label(1165, 655, "request details", 26)
label(1745, 655, "details provided", 26)

d.rounded_rectangle((170, 1070, 2830, 1260), radius=14, outline="black", width=3)
label(1500, 1122, "Scope note", 30, True)
label(1500, 1175, "PakistanOne currently saves the prepared application and tracking ID.", 29)
label(1500, 1220, "Authority review, decisions, and service completion represent the intended real-world process.", 27)

im.save(PNG, dpi=(300, 300))

# Editable draw.io source with the same states, decisions, and final marker.
mxfile = ET.Element("mxfile", host="app.diagrams.net", type="device")
diagram = ET.SubElement(mxfile, "diagram", id="gov-lifecycle", name="Government Application Lifecycle")
model = ET.SubElement(diagram, "mxGraphModel", dx="3000", dy="1400", grid="1", gridSize="10", page="1", pageWidth=str(W), pageHeight=str(H))
root = ET.SubElement(model, "root")
ET.SubElement(root, "mxCell", id="0")
ET.SubElement(root, "mxCell", id="1", parent="0")


def vertex(ident, value, x, y, w, h, style):
    cell = ET.SubElement(root, "mxCell", id=ident, value=value, style=style, vertex="1", parent="1")
    ET.SubElement(cell, "mxGeometry", x=str(x), y=str(y), width=str(w), height=str(h), **{"as": "geometry"})


def edge(ident, source, target, value="", waypoints=()):
    style = "edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;endArrow=block;endFill=1;strokeColor=#000000;strokeWidth=3;fontSize=26;"
    cell = ET.SubElement(root, "mxCell", id=ident, value=value, style=style, edge="1", parent="1", source=source, target=target)
    geo = ET.SubElement(cell, "mxGeometry", relative="1", **{"as": "geometry"})
    if waypoints:
        arr = ET.SubElement(geo, "Array", **{"as": "points"})
        for x, y in waypoints:
            ET.SubElement(arr, "mxPoint", x=str(x), y=str(y))


textstyle = "text;html=1;align=center;verticalAlign=middle;whiteSpace=wrap;strokeColor=none;fillColor=none;fontColor=#000000;"
statestyle = "rounded=1;arcSize=18;whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;strokeWidth=3;fontSize=30;fontStyle=1;"
vertex("title", "Government Application State Transition Diagram", 400, 45, 2200, 65, textstyle + "fontSize=48;fontStyle=1;")
vertex("subtitle", "PakistanOne Government Module — proposed real-world lifecycle", 650, 112, 1700, 45, textstyle + "fontSize=28;")
vertex("initial", "", 75, 433, 54, 54, "ellipse;fillColor=#000000;strokeColor=#000000;")
for ident, title, box in [
    ("prepared", "Application Prepared", (240, 395, 380, 130)),
    ("submitted", "Submitted to Authority", (750, 395, 390, 130)),
    ("review", "Under Review", (1270, 395, 350, 130)),
    ("approved", "Approved", (2070, 220, 330, 120)),
    ("completed", "Service Completed", (2505, 220, 335, 120)),
    ("rejected", "Rejected", (2070, 610, 330, 120)),
    ("information", "More Information Needed", (1270, 790, 350, 130)),
]:
    vertex(ident, title, *box, statestyle)
vertex("decision", "Decision", 1810, 380, 160, 160, "rhombus;whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;strokeWidth=3;fontSize=25;")
vertex("final_outer", "", 2870, 430, 60, 60, "ellipse;fillColor=#FFFFFF;strokeColor=#000000;strokeWidth=3;")
vertex("final_inner", "", 2883, 443, 34, 34, "ellipse;fillColor=#000000;strokeColor=#000000;")
vertex("final_label", "Final", 2720, 535, 120, 40, textstyle + "fontSize=24;")
vertex("note", "Scope note: PakistanOne currently saves the prepared application and tracking ID. Authority review, decisions, and service completion represent the intended real-world process.", 170, 1070, 2660, 190, "rounded=1;whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#000000;strokeWidth=2;fontSize=27;spacing=25;")
edge("e1", "initial", "prepared")
edge("e2", "prepared", "submitted", "Submit")
edge("e3", "submitted", "review", "Receive")
edge("e4", "review", "decision")
edge("e5", "decision", "approved", "[approved]")
edge("e6", "approved", "completed")
edge("e7", "decision", "rejected", "[rejected]")
edge("e8", "completed", "final_outer", waypoints=((2900, 280),))
edge("e9", "rejected", "final_outer", waypoints=((2900, 670),))
edge("e10", "review", "information", "request details", waypoints=((1365, 650),))
edge("e11", "information", "review", "details provided", waypoints=((1525, 650),))

ET.indent(mxfile, space="  ")
ET.ElementTree(mxfile).write(DRAWIO, encoding="utf-8", xml_declaration=True)
print(PNG)
print(DRAWIO)
