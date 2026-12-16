import os
from PIL import Image, ImageDraw, ImageFilter

OUT = r'D:\Closing'
S = 1024


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def background():
    img = Image.new('RGBA', (S, S), (0, 0, 0, 255))
    px = img.load()
    top = (5, 7, 10)
    bottom = (24, 18, 16)
    for y in range(S):
        t = y / (S - 1)
        c = lerp(top, bottom, t)
        for x in range(S):
            px[x, y] = (c[0], c[1], c[2], 255)

    glow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([S * 0.12, S * 0.08, S * 0.88, S * 0.88], fill=(96, 45, 28, 120))
    gd.ellipse([S * 0.28, S * 0.28, S * 0.72, S * 0.72], fill=(190, 130, 70, 80))
    glow = glow.filter(ImageFilter.GaussianBlur(110))
    img = Image.alpha_composite(img, glow)

    # 细微的暗角
    vig = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vig)
    vd.rectangle([0, 0, S, S], outline=(0, 0, 0, 160), width=60)
    vig = vig.filter(ImageFilter.GaussianBlur(80))
    return Image.alpha_composite(img, vig).convert('RGB')


def foreground():
    k = 2
    w = S * k
    img = Image.new('RGBA', (w, w), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    def P(points):
        return [(int(x * k), int(y * k)) for x, y in points]

    gold = (201, 162, 90, 255)
    gold_dim = (130, 100, 55, 255)
    paper = (243, 234, 216, 255)
    paper_edge = (198, 178, 142, 255)
    ink = (20, 17, 15, 255)
    red = (178, 58, 46, 255)
    red_dark = (110, 26, 22, 255)

    # 外圈金环，作为图标骨架
    d.ellipse(P([(150, 150), (874, 874)]), outline=gold_dim, width=18 * k)
    d.arc(P([(150, 150), (874, 874)]), 200, 340, fill=gold, width=18 * k)

    # 书封与投影
    d.polygon(P([(238, 350), (500, 400), (512, 410), (786, 350), (786, 742), (512, 800), (238, 742)]),
              fill=(54, 38, 28, 255), outline=(92, 66, 42, 255), width=8 * k)
    d.polygon(P([(238, 742), (512, 800), (786, 742), (786, 770), (512, 828), (238, 770)]),
              fill=(24, 17, 14, 255))

    # 打开的书
    left = [(250, 360), (500, 410), (500, 770), (250, 710)]
    right = [(512, 410), (774, 360), (774, 710), (512, 770)]
    d.polygon(P(left), fill=paper, outline=paper_edge, width=8 * k)
    d.polygon(P(right), fill=paper, outline=paper_edge, width=8 * k)
    d.line(P([(512, 410), (512, 770)]), fill=(130, 95, 55, 255), width=12 * k)

    # 书页上的细线
    line_color = (186, 160, 118, 255)
    for i in range(5):
        y = 470 + i * 52
        d.line(P([(288, y - 14), (462, y + 18)]), fill=line_color, width=5 * k)
        d.line(P([(550, y + 18), (724, y - 14)]), fill=line_color, width=5 * k)

    # 红色书签
    d.polygon(P([(624, 330), (672, 343), (672, 790), (648, 764), (624, 790)]), fill=red)
    d.line(P([(640, 342), (640, 770)]), fill=red_dark, width=5 * k)

    # 红圈与钥匙孔
    d.ellipse(P([(446, 458), (578, 590)]), fill=red)
    d.ellipse(P([(466, 478), (558, 570)]), fill=(236, 220, 190, 255))
    d.ellipse(P([(492, 504), (532, 544)]), fill=ink)
    d.polygon(P([(500, 534), (524, 534), (538, 620), (486, 620)]), fill=ink)

    # 书页边角的小红点，呼应“停馆”
    d.ellipse(P([(206, 742), (238, 774)]), fill=red)
    d.ellipse(P([(786, 742), (818, 774)]), fill=red)

    img = img.resize((S, S), Image.LANCZOS)
    return img


def main():
    bg = background().convert('RGBA')
    fg = foreground()

    paths = [
        os.path.join(OUT, 'AppScope', 'resources', 'base', 'media', 'background.png'),
        os.path.join(OUT, 'entry', 'src', 'main', 'resources', 'base', 'media', 'background.png'),
    ]
    bg.convert('RGB').save(paths[0], 'PNG')
    bg.convert('RGB').save(paths[1], 'PNG')

    fgs = [
        os.path.join(OUT, 'AppScope', 'resources', 'base', 'media', 'foreground.png'),
        os.path.join(OUT, 'entry', 'src', 'main', 'resources', 'base', 'media', 'foreground.png'),
    ]
    fg.save(fgs[0], 'PNG')
    fg.save(fgs[1], 'PNG')

    comp = Image.alpha_composite(bg, fg).convert('RGB')
    comp_paths = [
        os.path.join(OUT, 'entry', 'src', 'main', 'resources', 'base', 'media', 'startIcon.png'),
        os.path.join(OUT, 'docs', 'app-icon-preview.png'),
    ]
    comp.save(comp_paths[0], 'PNG')
    comp.save(comp_paths[1], 'PNG')
    print('icon generated', comp_paths)


if __name__ == '__main__':
    main()
