import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { DEATH_ROOM, EVIDENCES, ROOMS, SLOT_NAMES, VICTIM_AVATAR, WHERE, charOf, evidenceById, roomName } from '../model/CaseData';
import { Character, Claim, Conflict, Evidence, Place, Room } from '../model/Types';
import { GameService } from '../service/GameService';
import { claimById, knownClaims } from '../domain/CaseEngine';
import { Ink, Metrics } from '../common/Theme';

const GRID_ROOMS: string[] = ['entrance', 'reading', 'stacks', 'office', 'director', 'art'];

@Entry
@Component
struct MapPage {
  @State mapW: number = 340;
  @State mapH: number = 212;
  @State selected: string = '';
  @State slot: number = 0;
  @State actions: number = 3;
  @State here: Character[] = [];
  @State claimCount: number = 0;
  @State msg: string = '';
  @State tab: number = 0;
  @State evidences: Evidence[] = [];
  @State known: Claim[] = [];
  @State placed: Place[] = [];
  @State conflicts: Conflict[] = [];
  @State selectedClaim: string = '';
  @State openedEvidence: string = '';
  @State draggingId: string = '';
  @State pickedEvidence: string = '';
  @State tabFade: number = 1;
  private svc: GameService = GameService.get();

  setTab(t: number): void {
    if (this.tab === t) {
      return;
    }
    this.tabFade = 0;
    setTimeout(() => {
      this.tab = t;
      this.tabFade = 1;
    }, 110);
  }

  resolveEvidenceId(raw: string): string {
    if (evidenceById(raw) !== undefined) {
      return raw;
    }
    if (raw.indexOf('{') >= 0) {
      try {
        const obj = JSON.parse(raw) as Record<string, string>;
        const keys = ['extraInfo', 'extrainfo', 'id'];
        for (let i = 0; i < keys.length; i++) {
          const value = obj[keys[i]];
          if (value !== undefined && evidenceById(value) !== undefined) {
            return value;
          }
        }
      } catch (e) {
        // 忽略非 JSON 的拖动参数
      }
    }
    return '';
  }

  async aboutToAppear(): Promise<void> {
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    this.sync();
  }

  onPageShow(): void {
    this.sync();
  }

  sync(): void {
    this.slot = this.svc.state.slot;
    this.actions = this.svc.state.actions;
    this.evidences = EVIDENCES.filter((e: Evidence) => this.svc.state.hasClue(e.id));
    this.known = knownClaims(this.svc.state);
    this.claimCount = this.known.length;
    this.placed = this.svc.state.placed.slice();
    this.conflicts = this.svc.currentConflicts();
    this.here = this.peopleHere(this.slot, this.selected);
  }

  peopleHere(slot: number, roomId: string): Character[] {
    const result: Character[] = [];
    if (roomId.length === 0) {
      return result;
    }
    const row = WHERE[slot];
    if (row === undefined) {
      return result;
    }
    for (let i = 0; i < row.length; i++) {
      const parts = row[i].split(':');
      if (parts.length === 2 && parts[1] === roomId) {
        result.push(charOf(parts[0]));
      }
    }
    return result;
  }

  selectRoom(roomId: string): void {
    this.selected = this.selected === roomId ? '' : roomId;
    this.here = this.peopleHere(this.slot, this.selected);
    this.msg = '';
  }

  canAccuseNow(): boolean {
    return this.slot === 2 && this.actions === 0;
  }

  deathX(): number {
    const room = ROOMS.find((r: Room) => r.id === DEATH_ROOM);
    return room === undefined ? 76 : room.x + room.w * 0.15;
  }

  deathY(): number {
    const room = ROOMS.find((r: Room) => r.id === DEATH_ROOM);
    return room === undefined ? 60 : room.y + room.h * 0.55;
  }

  async search(): Promise<void> {
    if (this.selected.length === 0) {
      this.msg = '先点地图上的房间。';
      return;
    }
    if (!this.svc.canAct()) {
      this.msg = '这个时段已经没有行动次数了，先进入下一时段。';
      return;
    }
    const found = await this.svc.searchRoom(this.selected);
    if (found.length === 0) {
      this.msg = '这里没有可查的东西了。';
    } else {
      this.msg = `找到：${found.map((e: Evidence) => e.name).join('、')}`;
    }
    this.sync();
  }

  async advance(): Promise<void> {
    if (this.slot >= 2) {
      this.msg = '已经是最后一个时段。';
      return;
    }
    if (this.actions > 0) {
      const res = await promptAction.showDialog({
        title: '进入下一时段',
        message: `本时段还剩 ${this.actions} 次行动，提前进入会作废，确定吗？`,
        buttons: [{ text: '再想想', color: Ink.textDim }, { text: '进入下一时段', color: Ink.red }]
      });
      if (res.index !== 1) {
        return;
      }
    }
      const missed = await this.svc.nextSlot();
      this.sync();
      this.msg = `现在是 ${this.slotLabel(this.slot)}。${missed ? '某些线索好像被处理掉了。' : ''}`;
  }

  openSaveMenu(mode: number): void {
    router.pushUrl({ url: 'pages/SavePage', params: { mode: mode } });
  }

  claimsIn(slot: number, room: string): Place[] {
    return this.placed.filter((p: Place) => p.slot === slot && p.room === room);
  }

  async tapCell(slot: number, room: string): Promise<void> {
    if (this.selectedClaim.length > 0) {
      await this.svc.placeClaim(this.selectedClaim, slot, room);
      this.selectedClaim = '';
      this.sync();
      return;
    }
    const existing = this.placed.find((p: Place) => p.slot === slot && p.room === room);
    if (existing !== undefined) {
      await this.svc.removeClaim(existing.claimId);
      this.sync();
    }
  }

  slotLabel(slot: number): string {
    if (slot === 0) {
      return '21:00';
    }
    if (slot === 1) {
      return '23:00';
    }
    return '01:00';
  }

  evidenceText(): string {
    const found = EVIDENCES.find((e: Evidence) => e.id === this.openedEvidence);
    if (found === undefined) {
      return '点一下物证查看详情，或长按拖到人物头像上询问。';
    }
    return `${found.name}：${found.text}`;
  }

  openTalk(who: string, present: string = ''): void {
    const id = this.resolveEvidenceId(present);
    router.pushUrl({
      url: 'pages/TalkPage',
      params: { who: who, slot: this.slot, present: id }
    });
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(34)
          .fontColor(Ink.text)
          .width(36)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => router.back())
        Blank()
        Row({ space: 8 }) {
          Text('存档')
            .fontSize(13)
            .fontColor(Ink.text)
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .borderRadius(18)
            .border({ width: 1, color: Ink.line })
            .onClick(() => this.openSaveMenu(0))
          Text('读档')
            .fontSize(13)
            .fontColor(Ink.text)
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .borderRadius(18)
            .border({ width: 1, color: Ink.line })
            .onClick(() => this.openSaveMenu(1))
        }
      }
      .width('100%')
      .padding({ left: 8, right: Metrics.pad, top: 6, bottom: 10 })
      .alignItems(VerticalAlign.Center)

      Row() {
        Text(SLOT_NAMES[this.slot])
          .fontSize(13)
          .fontColor(Ink.gold)
          .fontWeight(FontWeight.Bold)
        Text(`行动 ${this.actions}/3`)
          .fontSize(12)
          .fontColor(this.actions > 0 ? Ink.text : Ink.red)
          .margin({ left: 12 })
        Blank()
        if (this.slot < 2) {
          Text('进入下一时段')
            .fontSize(12)
            .fontColor(Ink.paper)
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .borderRadius(14)
            .backgroundColor(this.actions === 0 ? Ink.red : Ink.panelSoft)
            .border({ width: 1, color: Ink.line })
            .onClick(() => {
              this.advance();
            })
        } else {
          Text('最后时段')
            .fontSize(12)
            .fontColor(Ink.textFaint)
        }
      }
      .width('100%')
      .padding({ left: 4, right: 4, bottom: 8 })
      .alignItems(VerticalAlign.Center)

      Stack() {
        Image($r('app.media.floor1'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Fill)

        ForEach(ROOMS, (room: Room) => {
          Stack({ alignContent: Alignment.TopStart }) {
            if (this.selected === room.id) {
              Text(room.name)
                .fontSize(10)
                .fontColor('#FFF6EC')
                .backgroundColor(Ink.red)
                .padding({ left: 5, right: 5, top: 1, bottom: 1 })
                .borderRadius(3)
            }
          }
          .width(this.mapW * room.w / 100)
          .height(this.mapH * room.h / 100)
          .position({ x: this.mapW * room.x / 100, y: this.mapH * room.y / 100 })
          .borderRadius(6)
          .border({
            width: this.selected === room.id ? 2 : 1,
            color: this.selected === room.id ? Ink.red : '#33B23A2E',
            style: BorderStyle.Dashed
          })
          .backgroundColor(this.selected === room.id ? '#33B23A2E' : '#00000000')
          .animation({ duration: 140 })
          .onClick(() => this.selectRoom(room.id))
        }, (room: Room) => room.id)

        Stack({ alignContent: Alignment.TopStart }) {
          Image(VICTIM_AVATAR)
            .width(26)
            .height(26)
            .borderRadius(13)
            .border({ width: 1, color: Ink.red })
            .backgroundColor(Ink.paper)
          Text('馆长 · 遗体')
            .fontSize(10)
            .fontColor('#FFF6EC')
            .backgroundColor(Ink.red)
            .padding({ left: 3, right: 3, top: 1, bottom: 1 })
            .borderRadius(3)
            .margin({ top: 26 })
        }
        .position({
          x: this.mapW * this.deathX() / 100 - 13,
          y: this.mapH * this.deathY() / 100 - 13
        })
        .width(60)
        .hitTestBehavior(HitTestMode.None)
      }
      .width('100%')
      .aspectRatio(1.6)
      .borderRadius(Metrics.radius)
      .backgroundColor(Ink.paper)
      .clip(true)
      .onAreaChange((oldValue: Area, newValue: Area) => {
        this.mapW = Number(newValue.width);
        this.mapH = Number(newValue.height);
      })

      Row() {
        Text(this.selected.length > 0 ? `你正看着「${roomName(this.selected)}」` : '点地图上的房间搜查物证')
          .fontSize(13)
          .fontColor(this.selected.length > 0 ? Ink.gold : Ink.textFaint)
          .layoutWeight(1)
        if (this.selected.length > 0) {
          Text('搜查')
            .fontSize(12)
            .fontColor('#FFF6EC')
            .padding({ left: 14, right: 14, top: 5, bottom: 5 })
            .borderRadius(14)
            .backgroundColor(Ink.red)
            .onClick(() => this.search())
        }
      }
      .width('100%')
      .margin({ top: 6 })

      Column() {
        Text(this.selected.length > 0
          ? `${this.slotLabel(this.slot)} · 「${roomName(this.selected)}」`
          : '点地图上的房间，查看这个时段谁在里面')
          .fontSize(13)
          .fontColor(Ink.textFaint)
          .width('100%')
        if (this.selected.length > 0) {
          if (this.here.length === 0) {
            Text('这里没有人。')
              .fontSize(12)
              .fontColor(Ink.textDim)
              .margin({ top: 8 })
              .width('100%')
          } else {
            Row({ space: 12 }) {
              ForEach(this.here, (c: Character) => {
                Column() {
                  Image(c.avatar)
                    .width(50)
                    .height(50)
                    .borderRadius(25)
                    .backgroundColor(Ink.paper)
                  Text(c.name)
                    .fontSize(13)
                    .fontColor(Ink.text)
                    .margin({ top: 4 })
                  Text('问话')
                    .fontSize(11)
                    .fontColor(Ink.gold)
                }
                .width(76)
                .onClick(() => {
                  if (this.pickedEvidence.length > 0) {
                    const id = this.pickedEvidence;
                    this.pickedEvidence = '';
                    this.openTalk(c.id, id);
                  } else {
                    this.openTalk(c.id);
                  }
                })
                .onDrop((event: DragEvent, extraParams?: string) => {
                  const raw = extraParams === undefined ? '' : extraParams;
                  const id = this.resolveEvidenceId(raw);
                  const finalId = id.length > 0 ? id : this.draggingId;
                  this.openTalk(c.id, finalId);
                  this.pickedEvidence = '';
                })
              }, (c: Character) => c.id)
            }
            .width('100%')
            .margin({ top: 8 })
            Text(this.pickedEvidence.length > 0
              ? '已选证物，点人物头像出示'
              : '点头像问话；按住证物拖到头像上，或先点证物再点人')
              .fontSize(13)
              .fontColor(Ink.textDim)
              .margin({ top: 6 })
              .width('100%')
          }
        }

        if (this.msg.length > 0) {
          Text(this.msg)
            .fontSize(14)
            .fontColor(Ink.gold)
            .margin({ top: 6 })
            .width('100%')
        }

      }
      .width('100%')
      .padding(12)
      .margin({ top: 8 })
      .borderRadius(Metrics.radius)
      .backgroundColor(Ink.panel)
      .alignItems(HorizontalAlign.Start)

      Row({ space: 8 }) {
        Text('证物栏')
          .fontSize(13)
          .fontColor(this.tab === 0 ? Ink.ink : Ink.text)
          .layoutWeight(1)
          .height(36)
          .textAlign(TextAlign.Center)
          .borderRadius(18)
          .backgroundColor(this.tab === 0 ? Ink.paper : Ink.panelSoft)
          .animation({ duration: 160 })
          .onClick(() => {
            this.setTab(0);
          })
        Text('时间线')
          .fontSize(13)
          .fontColor(this.tab === 1 ? Ink.ink : Ink.text)
          .layoutWeight(1)
          .height(36)
          .textAlign(TextAlign.Center)
          .borderRadius(18)
          .backgroundColor(this.tab === 1 ? Ink.paper : Ink.panelSoft)
          .animation({ duration: 160 })
          .onClick(() => {
            this.setTab(1);
          })
        Text('证词')
          .fontSize(13)
          .fontColor(this.tab === 2 ? Ink.ink : Ink.text)
          .layoutWeight(1)
          .height(36)
          .textAlign(TextAlign.Center)
          .borderRadius(18)
          .backgroundColor(this.tab === 2 ? Ink.paper : Ink.panelSoft)
          .animation({ duration: 160 })
          .onClick(() => {
            this.setTab(2);
          })
      }
      .width('100%')
      .margin({ top: 10 })

      Column() {
        if (this.tab === 0) {
          if (this.evidences.length === 0) {
            Text('还没有找到物证。去地图上的房间搜查。')
              .fontSize(12)
              .fontColor(Ink.textFaint)
              .width('100%')
          } else {
            Scroll() {
              Row({ space: 0 }) {
              ForEach(this.evidences, (e: Evidence) => {
                Column() {
                  Image(e.image)
                    .width(58)
                    .height(58)
                    .objectFit(ImageFit.Contain)
                    .draggable(true)
                    .onDragStart((event: DragEvent, extraParams?: string) => {
                      this.draggingId = e.id;
                      const info: DragItemInfo = { extraInfo: e.id };
                      return info;
                    })
                    .onDragEnd(() => {
                      this.draggingId = '';
                    })
                  Text(e.name)
                    .fontSize(12)
                    .fontColor(Ink.text)
                    .margin({ top: 2 })
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.slotLabel(e.slot))
                    .fontSize(10)
                    .fontColor(Ink.textFaint)
                }
                .width(86)
                .padding(5)
                .margin({ right: 4, bottom: 4 })
                .borderRadius(Metrics.radiusSmall)
                .backgroundColor(Ink.panelSoft)
                .border({ width: 1, color: this.openedEvidence === e.id ? Ink.gold : Ink.line })
                .onClick(() => {
                  this.openedEvidence = e.id;
                  this.pickedEvidence = e.id;
                  this.msg = `已选证物：${e.name}，点人物头像出示`;
                })
                .draggable(true)
                .onDragStart((event: DragEvent, extraParams?: string) => {
                  this.draggingId = e.id;
                  const info: DragItemInfo = { extraInfo: e.id };
                  return info;
                })
                .onDragEnd(() => {
                  this.draggingId = '';
                })
                .gesture(
                  PanGesture({ fingers: 1, direction: PanDirection.Up, distance: 16 })
                    .onActionStart(() => {
                      this.draggingId = e.id;
                    })
                    .onActionEnd(() => {
                      this.draggingId = '';
                      if (this.here.length > 0) {
                        this.openTalk(this.here[0].id, e.id);
                      } else {
                        this.msg = '先点一个有人的房间，再按住证物拖向人物头像';
                      }
                    })
                )
              }, (e: Evidence) => e.id)
              }
              .padding({ right: 6 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .height(102)
            .edgeEffect(EdgeEffect.Spring)

            Blank()

            Scroll() {
              Text(this.evidenceText())
                .fontSize(12)
                .lineHeight(18)
                .fontColor(Ink.textDim)
                .width('100%')
            }
            .width('100%')
            .height(64)
            .margin({ top: 6 })
            .scrollBar(BarState.On)
          }
        } else if (this.tab === 1) {
          if (this.conflicts.length > 0) {
            Text(`发现矛盾 ${this.conflicts.length} 处 · 查看矛盾并对质 →`)
              .fontSize(12)
              .fontColor(Ink.gold)
              .margin({ bottom: 4 })
              .width('100%')
              .onClick(() => router.pushUrl({ url: 'pages/TimelinePage' }))
          }
          Scroll() {
            Column() {
              Row() {
                Text('')
                  .width(34)
                ForEach(GRID_ROOMS, (room: string) => {
                  Text(roomName(room))
                    .fontSize(10)
                    .fontColor(Ink.textFaint)
                    .layoutWeight(1)
                    .textAlign(TextAlign.Center)
                }, (room: string) => room)
              }
              .width('100%')

              ForEach([0, 1, 2], (s: number) => {
                Row() {
                  Text(this.slotLabel(s))
                    .fontSize(10)
                    .fontColor(s === 0 ? Ink.gold : Ink.textFaint)
                    .width(34)
                  ForEach(GRID_ROOMS, (room: string) => {
                    Column() {
                      ForEach(this.claimsIn(s, room), (p: Place) => {
                        Text(charOf(claimById(p.claimId)?.who ?? 'guard').name)
                          .fontSize(9)
                          .fontColor(Ink.ink)
                          .padding({ left: 2, right: 2, top: 1, bottom: 1 })
                          .backgroundColor(Ink.paperDeep)
                          .borderRadius(3)
                          .margin({ top: 1 })
                      }, (p: Place) => p.claimId)
                    }
                    .layoutWeight(1)
                    .height(20)
                    .margin(1)
                    .borderRadius(6)
                    .border({
                      width: 1,
                      color: this.selectedClaim.length > 0 ? Ink.gold : Ink.line
                    })
                    .backgroundColor(Ink.panel)
                    .onClick(() => this.tapCell(s, room))
                  }, (room: string) => room)
                }
                .width('100%')
              }, (s: number) => `${s}`)

              Text(this.selectedClaim.length > 0 ? '已选中证词，点格子摆进去' : '在「证词」里点一条证词，再点格子摆放；点已摆的格子取下')
                .fontSize(11)
                .fontColor(this.selectedClaim.length > 0 ? Ink.gold : Ink.textFaint)
                .margin({ top: 2 })
                .width('100%')
              Text(`发现矛盾 ${this.conflicts.length} 处 · 记录 ${this.placed.length} 条`)
                .fontSize(11)
                .fontColor(Ink.textFaint)
                .margin({ top: 2 })
                .width('100%')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        } else {
          if (this.known.length === 0) {
            Text('还没有问出任何证词。去点嫌疑人的头像问话。')
              .fontSize(12)
              .fontColor(Ink.textFaint)
              .width('100%')
          } else {
            List({ space: 6 }) {
              ForEach(this.known, (c: Claim) => {
                ListItem() {
                  Column() {
                    Row() {
                      Text(charOf(c.who).name)
                        .fontSize(12)
                        .fontColor(Ink.red)
                      Text(this.slotLabel(c.slot))
                        .fontSize(11)
                        .fontColor(Ink.textFaint)
                        .margin({ left: 8 })
                    }
                    Text(c.text)
                      .fontSize(12)
                      .lineHeight(19)
                      .fontColor(Ink.text)
                      .margin({ top: 3 })
                      .width('100%')
                  }
                  .padding(9)
                  .width('100%')
                  .borderRadius(Metrics.radiusSmall)
                  .backgroundColor(Ink.panelSoft)
                  .border({ width: 1, color: this.selectedClaim === c.id ? Ink.gold : Ink.line })
                  .onClick(() => {
                    this.selectedClaim = c.id;
                    this.setTab(1);
                  })
                }
              }, (c: Claim) => c.id)
            }
            .layoutWeight(1)
            .width('100%')
            .scrollBar(BarState.Off)
          }
        }
      }
      .layoutWeight(1)
      .width('100%')
      .padding(10)
      .margin({ top: 8 })
      .borderRadius(Metrics.radius)
      .backgroundColor(Ink.panel)
      .alignItems(HorizontalAlign.Start)
      .opacity(this.tabFade)
      .translate({ y: this.tabFade === 1 ? 0 : 8 })
      .clip(true)
      .animation({ duration: 140 })

      Stack() {
        Column() {
          Text('我已经知道真相了！！')
            .fontSize(23)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.canAccuseNow() ? '#FFF1D6' : Ink.textFaint)
            .fontStyle(FontStyle.Italic)
            .letterSpacing(2)
            .textShadow(this.canAccuseNow() ? { radius: 8, color: '#5A1510', offsetX: 2, offsetY: 3 } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ top: 10, bottom: 10 })
        }
      }
      .width('100%')
      .margin({ top: 10, bottom: 18 })
      .borderRadius(28)
      .linearGradient({
        angle: 90,
        colors: this.canAccuseNow()
          ? [['#5A1510', 0.0], ['#B23A2E', 0.5], ['#5A1510', 1.0]]
          : [['#1C1A19', 0.0], ['#242120', 0.5], ['#1C1A19', 1.0]]
      })
      .border({ width: 2, color: this.canAccuseNow() ? Ink.gold : Ink.line })
      .opacity(this.canAccuseNow() ? 1 : 0.55)
      .animation({ duration: 260 })
      .onClick(() => {
        if (this.canAccuseNow()) {
          router.pushUrl({ url: 'pages/AccusePage' });
          return;
        }
      })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14 })
    .backgroundColor(Ink.bg)
  }

}
