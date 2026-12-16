from PIL import Image, ImageDraw

S = 1024
im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(im)

INK = (17, 17, 17, 255)
WHITE = (255, 255, 255, 255)

# 圆形徽章底
d.ellipse([40, 40, S - 40, S - 40], fill=WHITE, outline=INK, width=44)

# 肩膀与外套
d.rounded_rectangle([250, 610, 774, 880], radius=130, fill=INK)
# 脖子
d.rectangle([468, 500, 556, 630], fill=INK)
# 头
d.ellipse([368, 236, 656, 552], fill=INK)
# 帽冠与帽檐
d.rounded_rectangle([420, 138, 604, 276], radius=36, fill=INK)
d.rounded_rectangle([326, 250, 698, 298], radius=20, fill=INK)

# 眼镜
d.ellipse([432, 372, 504, 444], outline=WHITE, width=11)
d.ellipse([520, 372, 592, 444], outline=WHITE, width=11)
d.line([(504, 408), (520, 408)], fill=WHITE, width=8)

# 胡子
d.arc([462, 462, 562, 516], start=200, end=340, fill=WHITE, width=9)

# 白衬衫领口与黑领带
d.polygon([(512, 612), (424, 700), (600, 700)], fill=WHITE)
d.polygon([(512, 628), (488, 700), (512, 760), (536, 700)], fill=INK)

im.save(r"D:\Closing\entry\src\main\resources\base\media\av_director.png")
print("av_director.png written")
