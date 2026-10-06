from PIL import Image, ImageDraw, ImageFont
from pathlib import Path


OUT = Path(__file__).with_name("health-medicine-system-sequence.png")
S = 2
W, H = 1800, 1120
im = Image.new("RGB", (W * S, H * S), "white")
d = ImageDraw.Draw(im)

regular_path = r"C:\Windows\Fonts\arial.ttf"
bold_path = r"C:\Windows\Fonts\arialbd.ttf"


def font(size, bold=False):
    return ImageFont.truetype(bold_path if bold else regular_path, size * S)


def point(x, y):
    return (round(x * S), round(y * S))


def line(coords, width=2, dash=None):
    coords = [point(*p) for p in coords]
    if dash is None:
        d.line(coords, fill="black", width=width * S)
        return
    for a, b in zip(coords, coords[1:]):
        dx, dy = b[0] - a[0], b[1] - a[1]
        length = (dx * dx + dy * dy) ** 0.5
        if not length:
            continue
        at = 0
        while at < length:
            end = min(at + dash[0] * S, length)
            d.line(
                [(a[0] + dx * at / length, a[1] + dy * at / length),
                 (a[0] + dx * end / length, a[1] + dy * end / length)],
                fill="black", width=width * S,
            )
            at += sum(dash) * S


def text_center(x, y, value, size=23, bold=False):
    d.text(point(x, y), value, font=font(size, bold), fill="black", anchor="mt")


def text_left(x, y, value, size=22, bold=False):
    d.text(point(x, y), value, font=font(size, bold), fill="black", anchor="lt")


def box(x1, y1, x2, y2, width=2):
    d.rectangle([point(x1, y1), point(x2, y2)], outline="black", width=width * S)


def arrow(x1, x2, y, label, number, returning=False):
    line([(x1, y), (x2, y)], 2, (11, 7) if returning else None)
    direction = 1 if x2 > x1 else -1
    tip = point(x2, y)
    d.polygon([tip, point(x2 - direction * 14, y - 7), point(x2 - direction * 14, y + 7)], fill="black")
    text_center((x1 + x2) / 2, y - 42, f"{number}. {label}", 22)


def opt_frame(y1, y2, label):
    box(155, y1, 1645, y2)
    box(155, y1, 252, y1 + 43)
    text_left(176, y1 + 7, "opt", 22, True)
    text_left(274, y1 + 7, f"[{label}]", 20)


text_center(W / 2, 30, "SSD: Search Medicine and View Information", 36, True)
text_center(W / 2, 79, "System Sequence Diagram — PakistanOne Health Module", 24)

# Actor and system heads.
d.ellipse([point(285, 140), point(331, 186)], outline="black", width=3 * S)
line([(308, 186), (308, 256)], 3)
line([(263, 213), (353, 213)], 3)
line([(308, 256), (267, 306)], 3)
line([(308, 256), (349, 306)], 3)
text_center(308, 311, "User", 23)
box(1314, 156, 1566, 231, 2)
text_center(1440, 174, ":PakistanOne System", 23, True)

# Dashed lifelines, kept behind the message arrows.
line([(308, 355), (308, 1054)], 2, (9, 8))
line([(1440, 231), (1440, 1054)], 2, (9, 8))

arrow(308, 1440, 395, "searchMedicine(name or barcode)", 1)
arrow(1440, 308, 480, "displayMedicineInformation(details)", 2, True)

opt_frame(545, 760, "user views reviews or recommendations")
arrow(308, 1440, 645, "requestReviewsOrRecommendations(medicineId)", 3)
arrow(1440, 308, 718, "displayReviewsOrRecommendations(results)", 4, True)

opt_frame(795, 1010, "user submits a rating or review")
arrow(308, 1440, 895, "submitRatingOrReview(medicineId, feedback)", 5)
arrow(1440, 308, 968, "confirmFeedbackSaved()", 6, True)

im.save(OUT, dpi=(200, 200))
print(OUT)
