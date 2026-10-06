from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

OUTPUT = Path(__file__).parent / "government-application-state-transition.png"
W, H = 2600, 1400
image = Image.new("RGB", (W, H), "white")
draw = ImageDraw.Draw(image)

def font(size, bold=False):
    return ImageFont.truetype("C:/Windows/Fonts/" + ("arialbd.ttf" if bold else "arial.ttf"), size)

def label(x, y, value, size=32, bold=False):
    draw.text((x, y), value, font=font(size, bold), fill="black", anchor="mm")

def box(x, y, w, h, title):
    draw.rounded_rectangle((x, y, x+w, y+h), radius=24, outline="black", width=5)
    label(x+w/2, y+h/2, title, 38, True)

def arrow(x1, y1, x2, y2):
    draw.line((x1, y1, x2, y2), fill="black", width=5)
    if x2 > x1:
        draw.polygon([(x2,y2),(x2-24,y2-15),(x2-24,y2+15)], fill="black")
    elif y2 > y1:
        draw.polygon([(x2,y2),(x2-15,y2-24),(x2+15,y2-24)], fill="black")

label(W/2, 85, "Government Application State Transition Diagram", 54, True)
label(W/2, 145, "PakistanOne Government Module", 30)

# Initial pseudostate and transient form states.
draw.ellipse((90, 405, 140, 455), fill="black")
states = [
    (240, 370, 370, 120, "Eligibility"),
    (735, 370, 370, 120, "Documents"),
    (1230, 370, 440, 120, "Application Details"),
    (1795, 370, 370, 120, "Review"),
]
for state in states:
    box(*state)
arrow(140, 430, 240, 430)
arrow(610, 430, 735, 430)
arrow(1105, 430, 1230, 430)
arrow(1670, 430, 1795, 430)

label(672, 315, "Continue", 27, True)
label(672, 345, "[eligibility confirmed]", 24)
label(1168, 285, "Continue", 27, True)
label(1168, 318, "[documents ready", 24)
label(1168, 348, "and consent selected]", 24)
label(1732, 315, "Continue", 27, True)
label(1732, 345, "[required answers entered]", 24)

# User can return to earlier steps; these are ordinary transitions.
draw.line((1970, 490, 1970, 595, 430, 595, 430, 490), fill="black", width=4)
draw.polygon([(430,490),(416,514),(444,514)], fill="black")
label(1190, 630, "Back to an earlier step to correct information", 27)

box(1630, 830, 680, 135, "Application Prepared")
draw.line((1980, 490, 1980, 830), fill="black", width=5)
draw.polygon([(1980,830),(1965,806),(1995,806)], fill="black")
label(2190, 620, "Prepare application", 30, True)
label(2190, 662, "[declaration accepted", 26)
label(2190, 697, "and consent valid]", 26)
label(2190, 745, "/ create record and tracking ID", 25)

draw.rounded_rectangle((180, 1090, 2420, 1265), radius=14, outline="black", width=3)
label(1300, 1140, "The first four states are temporary steps in the mobile form.", 29)
label(1300, 1185, "Application Prepared is the status saved by the Government service.", 29)
label(1300, 1230, "If validation fails, the citizen remains at the current step and can retry.", 27)

image.save(OUTPUT, dpi=(300, 300))
print(OUTPUT)
