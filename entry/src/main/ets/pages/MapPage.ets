import { common } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { ACCUSE_MIN_EVIDENCE, CHARS, DEATH_ROOM, EVIDENCES, ROOMS, SLOT_NAMES, VICTIM_AVATAR, charOf, evidenceById, roomName } from '../model/CaseData';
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
  @State clueCount: number = 0;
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
    this.clueCount = this.svc.state.clues.length;
    this.evidences = EVIDENCES.filter((e: Evidence) => this.svc.state.hasClue(e.id));
    this.known = knownClaims(this.svc.state);
    this.claimCount = this.known.length;
    this.placed = this.svc.state.placed.slice();
    this.conflicts = this.svc.currentConflicts();
  }

  deathX(): number {
    const room = ROOMS.find((r: Room) => r.id === DEATH_ROOM);
    return room === undefined ? 84 : room.x + room.w / 2;
  }

  deathY(): number {
    const room = ROOMS.find((r: Room) => r.id === DEATH_ROOM);
    return room === undefined ? 45 : room.y + room.h / 2;
  }

  async search(): Promise<void> {
    if (this.selected.length === 0) {
      this.msg = '先点地图上的房间。';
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

  async openSaveMenu(mode: number): Promise<void> {
    try {
      const res = await promptAction.showActionMenu({
        title: mode === 0 ? '存档到哪一格' : '从哪一格读档',
        buttons: [
          { text: '存档位 1', color: '#E0C06A' },
          { text: '存档位 2', color: '#E0C06A' },
          { text: '存档位 3', color: '#E0C06A' }
        ]
      });
      if (res.index < 0 || res.index > 2) {
        return;
      }
      if (mode === 0) {
        const ok = await this.svc.manualSave(res.index);
        this.msg = ok ? `已存档到存档位 ${res.index + 1}` : '存档失败';
      } else {
        const ok = await this.svc.manualLoad(res.index);
        this.sync();
        this.msg = ok ? `已读取存档位 ${res.index + 1}` : `存档位 ${res.index + 1} 是空的`;
      }
    } catch (e) {
      // 取消菜单不提示
    }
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
      params: { who: who, slot: 0, present: id }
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
          .onClick(() => {
            this.selected = this.selected === room.id ? '' : room.id;
            this.msg = '';
          })
        }, (room: Room) => room.id)

        Stack({ alignContent: Alignment.TopStart }) {
          Image(VICTIM_AVATAR)
            .width(26)
            .height(26)
            .borderRadius(13)
            .border({ width: 1, color: Ink.red })
            .backgroundColor(Ink.paper)
          Text('馆长 · 遗体')
            .fontSize(8)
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
          .fontSize(11)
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
        Text('四名嫌疑人 · 点头像问话，或把下方物证拖到头像上')
          .fontSize(11)
          .fontColor(Ink.textFaint)
          .width('100%')
        Row({ space: 10 }) {
          ForEach(CHARS, (c: Character) => {
            Column() {
              Image(c.avatar)
                .width(50)
                .height(50)
                .borderRadius(25)
                .backgroundColor(Ink.paper)
              Text(c.name)
                .fontSize(11)
                .fontColor(Ink.text)
                .margin({ top: 4 })
            }
            .width(76)
            .onClick(() => this.openTalk(c.id))
            .onDrop((event: DragEvent, extraParams?: string) => {
              const raw = extraParams === undefined ? '' : extraParams;
              const id = this.resolveEvidenceId(raw);
              const finalId = id.length > 0 ? id : this.draggingId;
              this.openTalk(c.id, finalId);
            })
          }, (c: Character) => c.id)
        }
        .width('100%')
        .margin({ top: 8 })

        if (this.msg.length > 0) {
          Text(this.msg)
            .fontSize(12)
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
              Row({ space: 10 }) {
                ForEach(this.evidences, (e: Evidence) => {
                  Column() {
                    Image(e.image)
                      .width(52)
                      .height(52)
                      .objectFit(ImageFit.Contain)
                      .onDragStart((event: DragEvent, extraParams?: string) => {
                        this.draggingId = e.id;
                        const info: DragItemInfo = { extraInfo: e.id };
                        return info;
                      })
                    Text(e.name)
                      .fontSize(11)
                      .fontColor(Ink.text)
                      .margin({ top: 4 })
                    Text(this.slotLabel(e.slot))
                      .fontSize(9)
                      .fontColor(Ink.textFaint)
                  }
                  .width(78)
                  .padding(6)
                  .borderRadius(Metrics.radiusSmall)
                  .backgroundColor(Ink.panelSoft)
                  .border({ width: 1, color: this.openedEvidence === e.id ? Ink.gold : Ink.line })
                  .onClick(() => {
                    this.openedEvidence = e.id;
                  })
                  .onDragStart((event: DragEvent, extraParams?: string) => {
                    this.draggingId = e.id;
                    const info: DragItemInfo = { extraInfo: e.id };
                    return info;
                  })
                }, (e: Evidence) => e.id)
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')

            Text(this.evidenceText())
              .fontSize(12)
              .lineHeight(19)
              .fontColor(Ink.textDim)
              .margin({ top: 8 })
              .width('100%')
          }
        } else if (this.tab === 1) {
          Row() {
            Text('')
              .width(34)
            ForEach(GRID_ROOMS, (room: string) => {
              Text(roomName(room))
                .fontSize(8)
                .fontColor(Ink.textFaint)
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            }, (room: string) => room)
          }
          .width('100%')

          ForEach([0, 1, 2], (s: number) => {
            Row() {
              Text(this.slotLabel(s))
                .fontSize(9)
                .fontColor(s === 0 ? Ink.gold : Ink.textFaint)
                .width(34)
              ForEach(GRID_ROOMS, (room: string) => {
                Column() {
                  ForEach(this.claimsIn(s, room), (p: Place) => {
                    Text(charOf(claimById(p.claimId)?.who ?? 'guard').name)
                      .fontSize(8)
                      .fontColor(Ink.ink)
                      .padding({ left: 2, right: 2, top: 1, bottom: 1 })
                      .backgroundColor(Ink.paperDeep)
                      .borderRadius(3)
                      .margin({ top: 1 })
                  }, (p: Place) => p.claimId)
                }
                .layoutWeight(1)
                .height(26)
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
            .fontSize(9)
            .fontColor(this.selectedClaim.length > 0 ? Ink.gold : Ink.textFaint)
            .margin({ top: 2 })
            .width('100%')
          Text(`发现矛盾 ${this.conflicts.length} 处 · 记录 ${this.placed.length} 条`)
            .fontSize(10)
            .fontColor(Ink.textFaint)
            .margin({ top: 2 })
            .width('100%')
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
                        .fontSize(11)
                        .fontColor(Ink.red)
                      Text(this.slotLabel(c.slot))
                        .fontSize(10)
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
      .animation({ duration: 140 })

      Stack() {
        Text('我已经知道真相了！！')
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.clueCount >= ACCUSE_MIN_EVIDENCE ? '#FFF1D6' : Ink.textFaint)
          .fontStyle(FontStyle.Italic)
          .letterSpacing(2)
          .textShadow(this.clueCount >= ACCUSE_MIN_EVIDENCE ? { radius: 8, color: '#5A1510', offsetX: 2, offsetY: 3 } : { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 })
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 15, bottom: 15 })
      }
      .width('100%')
      .margin({ top: 10, bottom: 18 })
      .borderRadius(28)
      .linearGradient({
        angle: 90,
        colors: this.clueCount >= ACCUSE_MIN_EVIDENCE
          ? [['#5A1510', 0.0], ['#B23A2E', 0.5], ['#5A1510', 1.0]]
          : [['#1C1A19', 0.0], ['#242120', 0.5], ['#1C1A19', 1.0]]
      })
      .border({ width: 2, color: this.clueCount >= ACCUSE_MIN_EVIDENCE ? Ink.gold : Ink.line })
      .opacity(this.clueCount >= ACCUSE_MIN_EVIDENCE ? 1 : 0.55)
      .animation({ duration: 260 })
      .onClick(() => {
        if (this.clueCount < ACCUSE_MIN_EVIDENCE) {
          return;
        }
        router.pushUrl({ url: 'pages/AccusePage' });
      })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14 })
    .backgroundColor(Ink.bg)
  }
}
