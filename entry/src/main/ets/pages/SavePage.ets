import { common } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { Ink, Metrics } from '../common/Theme';
import { Header } from '../component/Widgets';
import { GameService, ManualSlot } from '../service/GameService';
import { knownClaims } from '../domain/CaseEngine';

interface SaveParams {
  mode?: number;
  fromHome?: boolean;
}

@Entry
@Component
struct SavePage {
  @State mode: number = 0;
  @State slots: ManualSlot[] = [];
  @State shown: boolean = false;
  @State currentClues: number = 0;
  @State currentClaims: number = 0;
  @State currentPlaced: number = 0;
  @State autoExists: boolean = false;
  @State fromHome: boolean = false;
  private svc: GameService = GameService.get();

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as SaveParams;
    this.mode = params.mode === undefined ? 0 : params.mode;
    this.fromHome = params.fromHome === true;
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    await this.reload();
    setTimeout(() => {
      this.shown = true;
    }, 40);
  }

  async reload(): Promise<void> {
    this.slots = await this.svc.manualSlots();
    this.currentClues = this.svc.state.clues.length;
    this.currentClaims = knownClaims(this.svc.state).length;
    this.currentPlaced = this.svc.state.placed.length;
    this.autoExists = this.svc.hasSave();
  }

  pad(n: number): string {
    return n < 10 ? `0${n}` : `${n}`;
  }

  formatTime(ms: number): string {
    if (ms <= 0) {
      return '较早的存档';
    }
    const d = new Date(ms);
    return `${d.getFullYear()}-${this.pad(d.getMonth() + 1)}-${this.pad(d.getDate())} ${this.pad(d.getHours())}:${this.pad(d.getMinutes())}`;
  }

  async saveTo(slot: ManualSlot): Promise<void> {
    if (slot.exists) {
      const res = await promptAction.showDialog({
        title: '覆盖存档',
        message: `存档位 ${slot.index + 1} 已有记录，确定覆盖吗？`,
        buttons: [
          { text: '取消', color: Ink.textDim },
          { text: '覆盖', color: Ink.red }
        ]
      });
      if (res.index !== 1) {
        return;
      }
    }
    const ok = await this.svc.manualSave(slot.index);
    await this.reload();
    promptAction.showToast({ message: ok ? `已保存到存档位 ${slot.index + 1}` : '保存失败' });
  }

  async loadFrom(slot: ManualSlot): Promise<void> {
    if (!slot.exists) {
      promptAction.showToast({ message: '这个存档位还是空的' });
      return;
    }
    const res = await promptAction.showDialog({
      title: '读取存档',
      message: `读取存档位 ${slot.index + 1} 后，会覆盖当前进度。`,
      buttons: [
        { text: '取消', color: Ink.textDim },
        { text: '读取', color: Ink.red }
      ]
    });
    if (res.index !== 1) {
      return;
    }
    const ok = await this.svc.manualLoad(slot.index);
    if (ok) {
      promptAction.showToast({ message: `已读取存档位 ${slot.index + 1}` });
      if (this.fromHome) {
        router.replaceUrl({ url: 'pages/MapPage' });
      } else {
        router.back();
      }
    } else {
      promptAction.showToast({ message: '读取失败' });
    }
  }

  continueAuto(): void {
    if (!this.autoExists) {
      promptAction.showToast({ message: '还没有可继续的进度' });
      return;
    }
    router.replaceUrl({ url: 'pages/MapPage' });
  }

  async deleteSlot(slot: ManualSlot): Promise<void> {
    if (!slot.exists) {
      return;
    }
    const res = await promptAction.showDialog({
      title: '删除存档',
      message: `确定删除存档位 ${slot.index + 1} 吗？`,
      buttons: [
        { text: '取消', color: Ink.textDim },
        { text: '删除', color: Ink.red }
      ]
    });
    if (res.index !== 1) {
      return;
    }
    await this.svc.manualDelete(slot.index);
    await this.reload();
    promptAction.showToast({ message: `已删除存档位 ${slot.index + 1}` });
  }

  build() {
    Column() {
      Header({
        title: this.mode === 0 ? '存档' : '读档',
        sub: this.mode === 0 ? '把当前调查进度保存到存档位' : '选择一份存档继续调查'
      })

      Column() {
        Row() {
          Text('当前进度')
            .fontSize(12)
            .fontColor(Ink.textFaint)
          Blank()
          Text(`物证 ${this.currentClues} · 证词 ${this.currentClaims} · 时间线 ${this.currentPlaced}`)
            .fontSize(12)
            .fontColor(Ink.gold)
        }
        .width('100%')
        if (this.mode === 1) {
          Text(this.autoExists ? '继续当前进度' : '还没有可继续的进度')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.autoExists ? '#FFF6EC' : Ink.textFaint)
            .textAlign(TextAlign.Center)
            .width('100%')
            .height(38)
            .borderRadius(19)
            .margin({ top: 10 })
            .backgroundColor(this.autoExists ? Ink.red : Ink.panelSoft)
            .onClick(() => this.continueAuto())
        }
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 12, bottom: 12 })
      .borderRadius(Metrics.radius)
      .backgroundColor(Ink.panel)
      .border({ width: 1, color: Ink.line })

      List({ space: 12 }) {
        ForEach(this.slots, (slot: ManualSlot) => {
          ListItem() {
            Column() {
              Row() {
                Text(`0${slot.index + 1}`)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(slot.exists ? Ink.ink : Ink.textFaint)
                  .width(36)
                  .height(36)
                  .textAlign(TextAlign.Center)
                  .borderRadius(18)
                  .backgroundColor(slot.exists ? Ink.gold : Ink.panelSoft)
                Column() {
                  Text(`存档位 ${slot.index + 1}`)
                    .fontSize(17)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Ink.text)
                  if (slot.exists) {
                    Text(this.formatTime(slot.savedAt))
                      .fontSize(11)
                      .fontColor(Ink.textFaint)
                      .margin({ top: 3 })
                  } else {
                    Text('空的')
                      .fontSize(11)
                      .fontColor(Ink.textFaint)
                      .margin({ top: 3 })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 12 })
                if (slot.exists) {
                  Text(slot.finished ? '已结案' : '调查中')
                    .fontSize(11)
                    .fontColor(slot.finished ? Ink.gold : Ink.textDim)
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(4)
                    .backgroundColor(Ink.panelSoft)
                }
              }
              .width('100%')

              if (slot.exists) {
                Row({ space: 8 }) {
                  Text(`物证 ${slot.clueCount}`)
                    .fontSize(11)
                    .fontColor(Ink.textDim)
                  Text(`证词 ${slot.claimCount}`)
                    .fontSize(11)
                    .fontColor(Ink.textDim)
                  Text(`时间线 ${slot.placedCount}`)
                    .fontSize(11)
                    .fontColor(Ink.textDim)
                }
                .width('100%')
                .margin({ top: 12 })
                if (slot.endingTitle.length > 0) {
                  Text(`结局：${slot.endingTitle}`)
                    .fontSize(12)
                    .fontColor(Ink.gold)
                    .margin({ top: 6 })
                    .width('100%')
                }
              } else {
                Text('还没有记录')
                  .fontSize(12)
                  .fontColor(Ink.textFaint)
                  .margin({ top: 10 })
                  .width('100%')
              }

              Row({ space: 10 }) {
                Text(this.mode === 0 ? (slot.exists ? '覆盖保存' : '保存到此') : '读取此档')
                  .fontSize(13)
                  .fontColor(this.mode === 1 && !slot.exists ? Ink.textFaint : '#FFF6EC')
                  .fontWeight(FontWeight.Medium)
                  .textAlign(TextAlign.Center)
                  .layoutWeight(1)
                  .height(40)
                  .borderRadius(20)
                  .backgroundColor(this.mode === 1 && !slot.exists ? Ink.panelSoft : Ink.red)
                  .onClick(() => {
                    if (this.mode === 0) {
                      this.saveTo(slot);
                    } else {
                      this.loadFrom(slot);
                    }
                  })
                if (slot.exists) {
                  Text('删除')
                    .fontSize(13)
                    .fontColor(Ink.redSoft)
                    .textAlign(TextAlign.Center)
                    .width(66)
                    .height(40)
                    .borderRadius(20)
                    .border({ width: 1, color: Ink.line })
                    .onClick(() => this.deleteSlot(slot))
                }
              }
              .width('100%')
              .margin({ top: 14 })
            }
            .width('100%')
            .padding(14)
            .borderRadius(Metrics.radius)
            .backgroundColor(Ink.panel)
            .border({ width: 1, color: slot.exists ? '#3A332D' : Ink.line })
          }
        }, (slot: ManualSlot) => `${slot.index}-${slot.exists}-${slot.savedAt}`)
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ top: 14, bottom: 20 })
      .scrollBar(BarState.Off)

      Text(this.mode === 0 ? '存档会保存当前全部调查进度。' : '读档会用所选存档覆盖当前进度。')
        .fontSize(11)
        .fontColor(Ink.textFaint)
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({ bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16 })
    .backgroundColor(Ink.bg)
    .opacity(this.shown ? 1 : 0)
    .translate({ y: this.shown ? 0 : 14 })
    .animation({ duration: 220 })
  }
}
