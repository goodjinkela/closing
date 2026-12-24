# 闭馆 · ONE NIGHT AT THE LIBRARY

《移动应用开发基础》期末大作业，选题方向一：**交互式剧情探索与多分支决策系统**。

一夜，五个人，一个不肯开口的真相。你是图书馆穹顶下的守护天使——别人看不见你，但你看得见每一盏灯、每一扇门、每一个人留下的痕迹。

21:00 闭馆后，馆长被发现死在书库。警察天亮前才会到。四名嫌疑人：保安、图书管理员、画家、记者。你需要找出**凶手**，还有那个替他补上漏洞的**共犯**。

## 玩法

1. **开场**：走进图书馆后直接进入玩法说明，不再强制播放序章。
2. **限时探索**：夜里分 21:00、23:00、01:00 三个时段，每个时段只有 3 次行动；搜查、问话、对质各消耗 1 次，重复查看不扣次数，提前进入下一时段会作废剩余行动。
3. **房间与人物**：点平面图上的房间才会看到这个时段在里面的人；人物会随时间段移动（例如 21:00 画家在画册区，23:00 到书库，01:00 回到画册区；记者 01:00 出现在入口）。再点「搜查」获得**当前时段限定**的物证（21:00 书库：后门锁扣、裁纸刀；23:00 书库：手电，入口：巡逻表，办公室：监控主机；01:00 办公室：账本）。错过时段未搜的物证会被凶手处理掉，跨时段时会提示「某些线索好像被处理掉了。」馆长遗体固定在书库。
4. **证物与反驳**：证物栏支持左右滑动浏览，点击证物可在下方查看详情；也可将证物**拖到嫌疑人头像上**询问（类似《逆转裁判》的"出示证物"）；在问话页也可直接点证物出示，对方会给出反驳或改口。
5. **时间线与对质**：底部「证物栏 / 时间线 / 证词」三栏切换，时间线为 3 时段 × 6 房间的网格，可摆放/取下证词并实时统计矛盾；出现矛盾后可点「查看矛盾并对质 →」进入完整时间线页，点「对质」消耗 1 次行动。
6. **指认**：进入最后一个时段（01:00）后，3 次行动全部用完时，底部艺术字按钮「我已经知道真相了！！」才会亮起并进入指认页。先选主谋，再选帮凶（最多两人；只选一人也能指认）。选完后在下方出现对应数量的空位，点击证物直接把关键证物填进空位（保安→手电；图书管理员→监控主机），不再播放人物反驳。点「说出你的结论」直接进入结局。
7. **结局**：按选择顺序与关键证物判定——主谋保安 + 帮凶图书管理员且证物正确 = 真相；只指认保安 = 普通结局 A；只指认图书管理员 = 普通结局 B；顺序错误、人物错误或关键证物错误 = 坏结局。结局图鉴跨周目保留。

## 页面

| 页面 | 作用 |
| --- | --- |
| Index | 首页：开始/继续、结局图鉴、清空进度 |
| GuidePage | 玩法说明（开场直接进入） |
| IntroPage | 旧版序章（保留兼容，当前流程不使用） |
| MapPage | 平面图热点、嫌疑人头像、底部三栏（证物/时间线/词）、艺术字指认按钮 |
| TalkPage | 仅头像 + 对话 + 证词选项 + 底部证物栏（可点击出示或拖到头像上） |
| AccusePage | 按顺序选主谋与帮凶（最多两人）、在下方空位填入关键证物、说出结论直接进入结局 |
| EndingPage | 四种结局展示，显示指认对象与凶手图标 |
| GalleryPage | 结局图鉴（跨周目解锁） |
| TimelinePage | 完整时间线、矛盾列表与对质页（从 MapPage 时间线栏进入） |
| CluesPage | 旧版独立页面（保留兼容，路由未再使用） |

## 运行

- DevEco Studio 5.0.13，HarmonyOS SDK 5.0.5（API 17）
- 模拟器 Huawei_Phone（1260×2720）

```powershell
$env:JAVA_HOME='D:\HUAWEI\DevEco Studio\jbr'
$env:NODE_HOME='D:\HUAWEI\DevEco Studio\tools\node'
$env:DEVECO_SDK_HOME='D:\HUAWEI\DevEco Studio\sdk'
$env:PATH="$env:JAVA_HOME\bin;$env:NODE_HOME;$env:PATH"
hvigorw --mode module -p product=default -p module=entry@default assembleHap --no-daemon

hdc install entry/build/default/outputs/default/entry-default-unsigned.hap
hdc shell aa start -a EntryAbility -b com.goodjinkela.closing
```

## 截图

| 首页 | 玩法说明 |
| --- | --- |
| ![首页](docs/latest-home.jpeg) | ![玩法说明](docs/latest-guide.jpeg) |

| 平面图 / 时间线 | 指认（选主谋、帮凶并填关键证物） |
| --- | --- |
| ![地图与时间线](docs/latest-timeline-conflict.jpeg) | ![指认](docs/latest-accuse.jpeg) |

| 存档 / 读档恢复 | 真相结局 |
| --- | --- |
| ![读档恢复](docs/latest-load.jpeg) | ![真相结局](docs/latest-ending.jpeg) |

## 演示录屏

https://github.com/user-attachments/assets/b0ad985d-0829-4e6d-bf3e-4db1aff6d5b7

备用下载：[docs/演示.mp4](https://github.com/goodjinkela/closing/raw/main/docs/%E6%BC%94%E7%A4%BA.mp4)

## 报告文件

- [查看 PDF 预览版报告](docs/移动应用开发基础-20240313222-姚逸-期末大作业报告.pdf)（GitHub 可直接在线预览）
- [下载 Word 提交版报告](移动应用开发基础-20240313222-姚逸-期末大作业报告.docx)

## 工程结构

```
entry/src/main/ets/
├── model/        类型定义与剧本数据（CaseData：4 名嫌疑人 + 馆长 + 天使；6 件物证；13 条证词；4 个结局）
├── domain/       纯逻辑引擎（CaseEngine：可摆证词、矛盾判定、结局裁决 judge(ids, evidenceIds)）
├── service/      GameService：状态、存档、页面调用的唯一入口
├── pages/        首页、序章、地图、问话、指认、结局、图鉴等
├── component/    Header / TagChip / PrimaryBtn 等复用组件
└── common/       配色与尺寸
```

## 存档

`@ohos.data.preferences`（`closing_store`）保存：已搜物证、已问话/出示证物标记、已摆证词、指认结果、已解锁结局。杀进程重进接着查。

## 说明

- 美术素材为黑白火柴人风格的头像、图书馆平面图、室外背景与手绘风证物图标，均放在 `entry/src/main/resources/base/media/`。
- 剧情、证据与裁决逻辑均为原创，`domain/CaseEngine` 不依赖 UI 与存储，可直接单测。
- 证物图标由 `tools/make_evidence.py` 生成；平面图补丁由 `tools/make_map_patch.py` 维护。
