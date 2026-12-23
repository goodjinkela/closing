import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { ACCUSE_MIN_CONFRONTS, charOf, SLOT_NAMES, roomName } from '../model/CaseData';
import { Claim, Conflict, Place } from '../model/Types';
import { GameService } from '../service/GameService';
import { claimById, knownClaims, placeOfClaim } from '../domain/CaseEngine';
import { Ink, Metrics } from '../common/Theme';
import { Header, TagChip } from '../component/Widgets';

const GRID_ROOMS: string[] = ['entrance', 'reading', 'stacks', 'office', 'director', 'art'];

@Entry
@Component
struct TimelinePage {
  @State slot: number = 0;
  @State known: Claim[] = [];
  @State placed: Place[] = [];
  @State conflicts: Conflict[] = [];
  @State selected: string = '';
  @State confronted: string[] = [];
  @State canAccuse: boolean = false;
  @State actions: number = 3;
  @State keyConfronts: number = 0;
  private svc: GameService = GameService.get();

  async aboutToAppear(): Promise<void> {
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    this.sync();
  }

  onPageShow(): void {
    this.sync();
  }

  sync(): void {
    this.slot = this.svc.state.slot;
    this.known = knownClaims(this.svc.state);
    this.placed = this.svc.state.placed.slice();
    this.conflicts = this.svc.currentConflicts();
    this.confronted = this.svc.state.confronted.slice();
    this.canAccuse = this.svc.state.slot === 2 && this.svc.state.actions === 0;
    this.actions = this.svc.state.actions;
    this.keyConfronts = this.svc.keyConfronts();
  }

  claimsIn(slot: number, room: string): Place[] {
    return this.placed.filter((p: Place) => p.slot === slot && p.room === room);
  }

  unplaced(): Claim[] {
    return this.known.filter((c: Claim) => placeOfClaim(this.svc.state, c.id) === undefined);
  }

  async tapCell(slot: number, room: string): Promise<void> {
    if (this.selected.length === 0) {
      return;
    }
    await this.svc.placeClaim(this.selected, slot, room);
    this.selected = '';
    this.sync();
  }

  async remove(claimId: string): Promise<void> {
    await this.svc.removeClaim(claimId);
    this.sync();
  }

  async confront(c: Conflict): Promise<void> {
    const res = await this.svc.confront(c.id);
    this.sync();
    await promptAction.showDialog({
      title: res.ok ? `对质 · ${c.title}` : '无法对质',
      message: res.message,
      buttons: [{ text: '记下', color: Ink.red }]
    });
  }

  @Builder
  claimCard(c: Claim) {
    Row() {
      Column() {
        Row() {
          Text(charOf(c.who).name)
            .fontSize(11)
            .fontColor(Ink.red)
          TagChip({ label: c.tag, tone: 2 })
        }
        Text(c.text)
          .fontSize(12)
          .fontColor(Ink.text)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(10)
    .borderRadius(Metrics.radiusSmall)
    .backgroundColor(Ink.panel)
    .border({ width: 1, color: this.selected === c.id ? Ink.gold : Ink.line })
    .onClick(() => {
      this.selected = this.selected === c.id ? '' : c.id;
    })
  }

  @Builder
  conflictRow(c: Conflict) {
    Row() {
      Column() {
        Text(c.title)
          .fontSize(13)
          .fontColor(Ink.text)
        Text(c.detail)
          .fontSize(11)
          .fontColor(Ink.textDim)
          .margin({ top: 3 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text(this.confronted.indexOf(c.id) >= 0 ? '已对质' : '对质')
        .fontSize(12)
        .fontColor(this.confronted.indexOf(c.id) >= 0 ? Ink.textFaint : Ink.paper)
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .borderRadius(14)
        .backgroundColor(this.confronted.indexOf(c.id) >= 0 ? Ink.panelSoft : Ink.red)
        .onClick(() => {
          if (this.confronted.indexOf(c.id) < 0) {
            this.confront(c);
          }
        })
    }
    .width('100%')
    .padding(10)
    .borderRadius(Metrics.radiusSmall)
    .backgroundColor(Ink.panel)
  }

  build() {
    Column() {
      Header({ title: '这一夜', sub: '把证词摆进「时段 × 房间」，摆错位置也算一种证据' })
      Text(`当前 ${SLOT_NAMES[this.slot]} · 行动 ${this.actions}/3 · 关键对质 ${this.keyConfronts}/${ACCUSE_MIN_CONFRONTS}`)
        .fontSize(11)
        .fontColor(Ink.gold)
        .width('100%')
        .margin({ bottom: 8 })

      Column() {
        Row() {
          Text('')
            .width(42)
          ForEach(GRID_ROOMS, (room: string) => {
            Text(roomName(room))
              .fontSize(9)
              .fontColor(Ink.textFaint)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          }, (room: string) => room)
        }
        .width('100%')

        ForEach([0, 1, 2], (s: number) => {
          Row() {
            Text(SLOT_NAMES[s].split(' ')[0])
              .fontSize(10)
              .fontColor(s === this.slot ? Ink.gold : Ink.textFaint)
              .width(42)
            ForEach(GRID_ROOMS, (room: string) => {
              Column() {
                ForEach(this.claimsIn(s, room), (p: Place) => {
                  Column() {
                    Text(charOf(claimById(p.claimId)?.who ?? 'guard').name)
                      .fontSize(9)
                      .fontColor(Ink.ink)
                    Text(claimById(p.claimId)?.tag ?? '')
                      .fontSize(8)
                      .fontColor(Ink.inkSoft)
                  }
                  .padding({ left: 2, right: 2, top: 1, bottom: 1 })
                  .backgroundColor(Ink.paperDeep)
                  .borderRadius(3)
                  .margin({ top: 2 })
                  .onClick(() => this.remove(p.claimId))
                }, (p: Place) => p.claimId)
              }
              .layoutWeight(1)
              .height(78)
              .margin(3)
              .borderRadius(8)
              .border({
                width: 1,
                color: this.selected.length > 0 ? Ink.gold : Ink.line
              })
              .backgroundColor(Ink.panel)
              .onClick(() => this.tapCell(s, room))
            }, (room: string) => room)
          }
          .width('100%')
        }, (s: number) => `${s}`)
      }
      .width('100%')
      .padding(8)
      .borderRadius(Metrics.radius)
      .backgroundColor(Ink.panelSoft)

      Text(this.selected.length > 0 ? '选好了句子，点一个格子把它摆进去' : '先点下方的一句证词，再点格子')
        .fontSize(11)
        .fontColor(this.selected.length > 0 ? Ink.gold : Ink.textFaint)
        .margin({ top: 8, bottom: 4 })
        .width('100%')

      List({ space: 8 }) {
        ForEach(this.unplaced(), (c: Claim) => {
          ListItem() {
            this.claimCard(c)
          }
        }, (c: Claim) => c.id)

        if (this.unplaced().length === 0) {
          ListItem() {
            Text(this.known.length === 0 ? '这一夜还没问出能摆上桌的话。' : '证词都已经摆进时间线了。')
              .fontSize(12)
              .fontColor(Ink.textFaint)
              .width('100%')
              .padding({ top: 8 })
          }
        }

        if (this.conflicts.length > 0) {
          ListItem() {
            Text(`发现矛盾 ${this.conflicts.length} 处`)
              .fontSize(12)
              .fontColor(Ink.gold)
              .width('100%')
              .padding({ top: 6 })
          }
          ForEach(this.conflicts, (c: Conflict) => {
            ListItem() {
              this.conflictRow(c)
            }
          }, (c: Conflict) => c.id)
        }
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ bottom: 12 })
      .scrollBar(BarState.Off)

      Row({ space: 10 }) {
        Text('返回')
          .fontSize(13)
          .fontColor(Ink.text)
          .layoutWeight(0.9)
          .height(44)
          .textAlign(TextAlign.Center)
          .borderRadius(22)
          .border({ width: 1, color: Ink.line })
          .onClick(() => router.back())
        Text('我已经知道真相了！！')
          .fontSize(13)
          .fontColor(this.canAccuse ? '#FFF6EC' : Ink.textFaint)
          .layoutWeight(1.1)
          .height(44)
          .textAlign(TextAlign.Center)
          .borderRadius(22)
          .backgroundColor(this.canAccuse ? Ink.red : Ink.panelSoft)
          .onClick(() => {
            if (this.canAccuse) {
              router.pushUrl({ url: 'pages/AccusePage' });
            }
          })
      }
      .width('100%')
      .margin({ top: 8, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14 })
    .backgroundColor(Ink.bg)
  }
}
