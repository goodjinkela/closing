from PIL import Image, ImageDraw, ImageFont
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'entry', 'src', 'main', 'resources', 'base', 'media')
os.makedirs(OUT, exist_ok=True)

INK = (27, 23, 21, 255)
PAPER = (242, 235, 221, 255)
DIM = (154, 144, 133, 255)
RED = (178, 58, 46, 255)
GOLD = (201, 162, 39, 255)
DARK = (22, 20, 20, 255)
LINE = (60, 54, 48, 255)


def base():
    img = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([6, 6, 250, 250], radius=26, fill=DARK, outline=GOLD, width=4)
    d.rounded_rectangle([16, 16, 240, 240], radius=18, outline=(44, 40, 37, 255), width=2)
    return img, d


def font(size):
    for name in ('arial.ttf', 'consola.ttf', 'msyh.ttc'):
        p = os.path.join('C:\\Windows\\Fonts', name)
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def save(img, name):
    img.save(os.path.join(OUT, name))


def door():
    img, d = base()
    d.rectangle([76, 46, 180, 220], fill=(38, 33, 29, 255), outline=PAPER, width=5)
    d.rectangle([92, 62, 164, 112], outline=DIM, width=4)
    d.rectangle([92, 128, 164, 204], outline=DIM, width=4)
    d.ellipse([145, 136, 158, 150], fill=GOLD)
    d.line([(66, 150), (100, 166), (74, 186)], fill=RED, width=6)
    d.line([(66, 120), (96, 134)], fill=RED, width=5)
    d.arc([48, 88, 124, 170], 120, 230, fill=PAPER, width=5)
    save(img, 'ev_door.png')


def torch():
    img, d = base()
    d.rectangle([92, 78, 164, 196], fill=(78, 70, 62, 255), outline=PAPER, width=5)
    d.rectangle([84, 64, 172, 88], fill=DIM, outline=PAPER, width=4)
    d.rectangle([104, 104, 152, 118], fill=GOLD)
    d.rectangle([104, 136, 152, 150], fill=GOLD)
    d.rectangle([108, 166, 148, 178], fill=LINE)
    d.ellipse([176, 72, 216, 92], fill=(255, 228, 130, 220))
    d.polygon([(172, 82), (238, 54), (238, 118)], fill=(255, 228, 130, 90))
    d.arc([66, 96, 120, 180], 90, 270, fill=RED, width=5)
    save(img, 'ev_torch.png')


def sheet():
    img, d = base()
    d.polygon([(64, 42), (192, 42), (192, 214), (64, 214)], fill=PAPER, outline=INK)
    d.line([(82, 78), (174, 78)], fill=LINE, width=4)
    d.line([(82, 102), (174, 102)], fill=LINE, width=4)
    d.line([(82, 140), (150, 140)], fill=LINE, width=4)
    d.line([(82, 164), (150, 164)], fill=LINE, width=4)
    d.line([(82, 102), (110, 102)], fill=RED, width=7)
    d.line([(150, 188), (176, 188)], fill=RED, width=5)
    d.line([(66, 190), (92, 202)], fill=RED, width=6)
    save(img, 'ev_sheet.png')


def cctv():
    img, d = base()
    d.rounded_rectangle([44, 58, 212, 174], radius=10, fill=(30, 38, 42, 255), outline=PAPER, width=5)
    d.rectangle([64, 76, 192, 152], fill=(8, 10, 12, 255))
    d.line([(16, 16), (56, 56)], fill=LINE, width=4)
    d.line([(188, 76), (212, 76)], fill=DIM, width=4)
    d.rectangle([112, 174, 144, 200], fill=DIM, outline=PAPER)
    d.line([(88, 204), (168, 204)], fill=PAPER, width=6)
    d.ellipse([178, 64, 194, 80], fill=RED)
    f = font(22)
    d.text((92, 100), '23:00', fill=RED, font=f)
    save(img, 'ev_cctv.png')


def ledger():
    img, d = base()
    d.polygon([(52, 58), (126, 48), (126, 208), (52, 220)], fill=PAPER, outline=INK)
    d.polygon([(130, 48), (204, 58), (204, 220), (130, 208)], fill=(228, 218, 200, 255), outline=INK)
    d.line([(72, 84), (108, 80)], fill=LINE, width=4)
    d.line([(72, 108), (108, 104)], fill=LINE, width=4)
    d.line([(72, 132), (108, 128)], fill=LINE, width=4)
    d.line([(148, 84), (186, 88)], fill=LINE, width=4)
    d.line([(148, 108), (186, 112)], fill=LINE, width=4)
    d.line([(148, 132), (168, 136)], fill=LINE, width=4)
    d.line([(126, 48), (126, 208)], fill=INK, width=3)
    d.line([(186, 84), (204, 72)], fill=RED, width=5)
    d.line([(186, 94), (204, 82)], fill=RED, width=5)
    save(img, 'ev_ledger.png')


def knife():
    img, d = base()
    d.polygon([(62, 190), (150, 62), (176, 74), (88, 202)], fill=PAPER, outline=INK)
    d.line([(84, 178), (160, 76)], fill=(140, 134, 124, 255), width=5)
    d.polygon([(46, 198), (82, 176), (90, 190), (54, 212)], fill=(70, 44, 32, 255), outline=PAPER)
    d.line([(150, 62), (176, 74)], fill=GOLD, width=5)
    d.ellipse([148, 88, 178, 118], fill=RED)
    d.ellipse([134, 112, 152, 126], fill=RED)
    d.ellipse([166, 70, 184, 86], fill=RED)
    d.line([(198, 150), (210, 176)], fill=RED, width=5)
    save(img, 'ev_knife.png')

door()
torch()
sheet()
cctv()
ledger()
knife()
print('ok')
