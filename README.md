# 闭馆 · ONE NIGHT AT THE LIBRARY

《移动应用开发基础》期末大作业，选题方向一：**交互式剧情探索与多分支决策系统**。

一夜，七个人，一个不肯开口的真相。你是被锁在图书馆里的夜班管理员，从 21:00 闭馆到 01:00 发现馆长，只有 **6 次行动**：问话、搜查、摆放证词、对质。凑够矛盾才能指认，指认谁、用什么理由，决定你拿到哪一个结局。

## 玩法

1. **平面图探索**：点平面图上的房间站进去，房间里的「在场的人」会浮出来。
2. **问话 / 搜查**：各消耗 1 个行动点，每个时段只有 2 点。
3. **时间线**：把证词卡片摆进「时段 × 房间」的格子里。摆错位置不只是错，还会变成一条矛盾。
4. **对质**：矛盾可以当面戳穿，戳穿会解锁新的证词（改口）。
5. **指认**：满 2 条矛盾、进入 01:00 才能指认。选「人 + 理由」，组合错只能拿到侥幸结局。

## 页面

| 页面 | 作用 |
| --- | --- |
| Index | 开场、继续进度、结局图鉴入口 |
| MapPage | 平面图热点、在场的人、问话 / 搜查、推进时段 |
| TalkPage | 立绘 + 台词 + 证词卡 |
| TimelinePage | 时段 × 房间网格、证词卡片、矛盾列表、对质 |
| CluesPage | 物证本 |
| AccusePage | 选人 + 选理由 → 说出结论 |
| EndingPage | 四种结局展示 |
| GalleryPage | 结局图鉴（跨周目解锁） |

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

| 首页 | 平面图 |
| --- | --- |
| ![首页](docs/shot-index.jpeg) | ![平面图](docs/shot-map.jpeg) |

| 问话 | 时间线 |
| --- | --- |
| ![问话](docs/shot-talk.jpeg) | ![时间线](docs/shot-timeline.jpeg) |

| 对质 | 指认 |
| --- | --- |
| ![对质](docs/shot-confront.jpeg) | ![指认](docs/shot-accuse.jpeg) |

| 结局 | 图鉴 |
| --- | --- |
| ![结局](docs/shot-ending.jpeg) | ![图鉴](docs/shot-gallery.jpeg) |

## 工程结构

```
entry/src/main/ets/
├── model/        类型定义与剧本数据（CaseData：5 人 / 5 件物证 / 14 条证词 / 4 个结局）
├── domain/       纯逻辑引擎（CaseEngine：可摆证词、矛盾判定、对质、结局裁决）
├── service/      GameService：状态、存档、页面调用的唯一入口
├── pages/        8 个页面
├── component/    Header / TagChip / PrimaryBtn 等复用组件
└── common/       配色与尺寸
```

## 存档

`@ohos.data.preferences`（`closing_store`）保存：当前时段与行动点、已问话、已搜物证、已摆证词、已对质、已解锁结局。杀进程重进接着查。

## 说明

- 美术素材为黑白火柴人风格的头像、立绘、图书馆平面图与室外背景，均放在 `entry/src/main/resources/base/media/`。
- 剧情、证据与矛盾判定都是原创，`domain/CaseEngine` 不依赖 UI 与存储，可直接单测。
