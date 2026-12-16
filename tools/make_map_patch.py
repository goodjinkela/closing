from pathlib import Path
import shutil

from PIL import Image, ImageDraw, ImageFont

media = Path(r"D:\Closing\entry\src\main\resources\base\media")
source = media / "floor1.png"
backup = Path(r"D:\Closing\tools\floor1_original.png")
if not backup.exists():
    shutil.copy(source, backup)

im = Image.open(backup).convert("RGB")
d = ImageDraw.Draw(im)
WHITE = (255, 255, 255)
BLACK = (0, 0, 0)

def font(size):
    for path in (r"C:\Windows\Fonts\msyh.ttc", r"C:\Windows\Fonts\simhei.ttf"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            continue
    return None

# 1) 窗户内侧的书架空出来：有窗的位置不贴墙摆书架
# 顶部两扇窗
for x0, x1 in ((300, 449), (600, 749)):
    d.rectangle([x0, 174, x1, 240], fill=WHITE)
# 底部左窗（办公室区域会重画，这里也先清空）
d.rectangle([280, 700, 419, 806], fill=WHITE)
# 底部右窗
d.rectangle([1000, 700, 1129, 806], fill=WHITE)
# 左侧两扇窗
for y0, y1 in ((300, 449), (520, 649)):
    d.rectangle([154, y0, 220, y1], fill=WHITE)
# 右侧两扇窗
for y0, y1 in ((300, 449), (520, 649)):
    d.rectangle([1380, y0, 1446, y1], fill=WHITE)

# 2) 在图书管理员室左侧的空地上画一间“办公室”
d.rectangle([154, 600, 220, 806], fill=WHITE)
d.rectangle([176, 600, 480, 806], fill=WHITE)
# 墙：上、左、右（下墙沿用外墙）
d.rectangle([176, 600, 480, 614], fill=BLACK)
d.rectangle([176, 600, 190, 806], fill=BLACK)
d.rectangle([466, 600, 480, 806], fill=BLACK)
# 办公室门
d.rectangle([300, 596, 365, 618], fill=WHITE)
d.line([(365, 600), (365, 660)], fill=BLACK, width=4)
d.arc([305, 540, 425, 660], start=90, end=180, fill=BLACK, width=4)
# 办公室标签和桌子
d.text((205, 668), "办公室", font=font(30), fill=BLACK)
d.rectangle([220, 724, 350, 784], outline=BLACK, width=3)
d.rectangle([398, 730, 446, 790], outline=BLACK, width=3)

# 3) 楼梯改成封锁
d.rectangle([1115, 210, 1355, 430], fill=WHITE)
d.rectangle([1135, 225, 1335, 372], outline=BLACK, width=8)
d.line([(1148, 238), (1322, 359)], fill=BLACK, width=9)
d.line([(1322, 238), (1148, 359)], fill=BLACK, width=9)
d.rectangle([1190, 264, 1285, 330], fill=WHITE)
d.text((1205, 270), "封锁", font=font(46), fill=BLACK)
# 原楼梯下方的说明改为封锁提示
d.rectangle([1160, 385, 1335, 430], fill=WHITE)
d.text((1180, 392), "楼梯 · 封锁", font=font(24), fill=BLACK)

# 4) 右侧墙（书库外墙）开一道后门，位置避开右侧窗户
d.rectangle([1380, 660, 1446, 806], fill=WHITE)
d.rectangle([1442, 690, 1465, 760], fill=WHITE)
d.line([(1442, 690), (1465, 690)], fill=BLACK, width=4)
d.line([(1442, 760), (1465, 760)], fill=BLACK, width=4)
d.line([(1459, 692), (1397, 692)], fill=BLACK, width=4)
d.arc([1397, 630, 1521, 754], start=90, end=180, fill=BLACK, width=4)
d.text((1468, 706), "后门", font=font(24), fill=BLACK)

im.save(source)
print("floor1.png patched: windows cleared, office added, stairs blocked, back door added")
