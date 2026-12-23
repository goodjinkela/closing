import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { GameService } from '../service/GameService';
import { ENDINGS } from '../model/CaseData';
import { Ink, Metrics } from '../common/Theme';
import { GhostBtn, PrimaryBtn } from '../component/Widgets';

@Entry
@Component
struct Index {
  @State ready: boolean = false;
  @State hasSave: boolean = false;
  @State hasManualSave: boolean = false;
  @State hasAnySave: boolean = false;
  @State finished: boolean = false;
  @State collected: number = 0;
  private svc: GameService = GameService.get();
  private inited: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    this.refresh();
    await this.refreshSlots();
    this.inited = true;
  }

  onPageShow(): void {
    if (this.inited) {
      this.refresh();
      this.refreshSlots();
    }
  }

  refresh(): void {
    this.hasSave = this.svc.hasSave();
    this.finished = this.svc.state.ending.length > 0;
    this.collected = this.svc.unlocked.length;
    this.hasAnySave = this.hasSave || this.hasManualSave;
    this.ready = true;
  }

  async refreshSlots(): Promise<void> {
    const slots = await this.svc.manualSlots();
    let exists = false;
    for (let i = 0; i < slots.length; i++) {
      if (slots[i].exists) {
        exists = true;
      }
    }
    this.hasManualSave = exists;
    this.hasAnySave = this.hasSave || exists;
  }

  async start(): Promise<void> {
    await this.svc.newGame();
    router.pushUrl({ url: 'pages/GuidePage' });
  }

  async clearAll(): Promise<void> {
    const res = await promptAction.showDialog({
      title: '清空进度',
      message: '本局进度与结局收集都会清空，确定吗？',
      buttons: [{ text: '再想想', color: Ink.textDim }, { text: '清空', color: Ink.red }]
    });
    if (res.index === 1) {
      await this.svc.clearAll();
      this.refresh();
      await this.refreshSlots();
    }
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Image($r('app.media.bg_outer'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(this.ready ? 0.95 : 0)
        .scale({ x: this.ready ? 1 : 1.06, y: this.ready ? 1 : 1.06 })
        .animation({ duration: 900 })

      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#660B0B0C', 0.0], ['#B30B0B0C', 0.35], ['#F20B0B0C', 0.66], [Ink.bg, 1.0]]
        })

      Column() {
        Column() {
          Text('LIBRARY  ·  ONE NIGHT')
            .fontSize(11)
            .letterSpacing(2)
            .fontColor(Ink.gold)
          Text('闭馆')
            .fontSize(64)
            .fontWeight(FontWeight.Bold)
            .fontColor(Ink.paper)
            .letterSpacing(8)
            .margin({ top: 10 })
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .opacity(this.ready ? 1 : 0)
        .translate({ y: this.ready ? 0 : 24 })
        .animation({ duration: 520 })

        Column() {
          PrimaryBtn({
            label: this.finished ? '开始新的一夜' : (this.hasAnySave ? '继续游戏' : '走进图书馆'),
            onTap: () => {
              if (this.hasAnySave && !this.finished) {
                router.pushUrl({ url: 'pages/SavePage', params: { mode: 1, fromHome: true } });
              } else {
                this.start();
              }
            }
          })
          if (!this.hasAnySave || this.finished) {
            GhostBtn({
              label: '继续游戏',
              usable: this.hasAnySave,
              onTap: () => {
                router.pushUrl({ url: 'pages/SavePage', params: { mode: 1, fromHome: true } });
              }
            })
            .margin({ top: 10 })
          }
          if (this.hasAnySave && !this.finished) {
            GhostBtn({
              label: '重新开始这一夜',
              onTap: () => {
                this.start();
              }
            })
            .margin({ top: 10 })
          }
          Row({ space: 12 }) {
            Text(`结局 ${this.collected} / ${ENDINGS.length}`)
              .fontSize(13)
              .fontColor(Ink.textDim)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .height(44)
              .borderRadius(22)
              .border({ width: 1, color: Ink.line })
              .onClick(() => router.pushUrl({ url: 'pages/GalleryPage' }))
            Text('清空进度')
              .fontSize(13)
              .fontColor(Ink.textDim)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .height(44)
              .borderRadius(22)
              .border({ width: 1, color: Ink.line })
              .onClick(() => this.clearAll())
          }
          .width('100%')
          .margin({ top: 12 })
        }
        .margin({ top: 150 })
        .opacity(this.ready ? 1 : 0)
        .translate({ y: this.ready ? 0 : 30 })
        .animation({ duration: 620, delay: 120 })

        Blank()

        Text('21:00 命案  ·  23:00 停电  ·  01:00 天亮前')
          .fontSize(11)
          .fontColor(Ink.textFaint)
          .letterSpacing(1)
          .margin({ bottom: 18 })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 28, right: 28, top: 96, bottom: 20 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
