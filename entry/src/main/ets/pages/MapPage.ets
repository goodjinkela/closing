import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { charOf, ROOMS, SLOT_NAMES, WHERE, roomName } from '../model/CaseData';
import { Room } from '../model/Types';
import { GameService } from '../service/GameService';
import { Ink, Metrics } from '../common/Theme';
import { Header } from '../component/Widgets';

@Entry
@Component
struct MapPage {
  @State mapW: number = 340;
  @State mapH: number = 212;
  @State selected: string = '';
  @State slot: number = 0;
  @State actions: number = 2;
  @State clueCount: number = 0;
  @State talkCount: number = 0;
  @State msg: string = '';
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
    this.actions = this.svc.state.actions;
    this.clueCount = this.svc.state.clues.length;
    this.talkCount = this.svc.state.flags.filter((f: string) => f.startsWith('talk:')).length;
  }

  here(): string[] {
    const ids: string[] = [];
    WHERE[this.slot].forEach((entry: string) => {
      const parts = entry.split(':');
      if (this.selected.length === 0 || parts[1] === this.selected) {
        ids.push(parts[0]);
      }
    });
    return ids;
  }

  async search(): Promise<void> {
    const res = await this.svc.search(this.selected);
    this.msg = res.message;
    this.sync();
  }

  async next(): Promise<void> {
    if (this.slot >= 2) {
      router.pushUrl({ url: 'pages/AccusePage' });
      return;
    }
    if (this.actions > 0) {
      promptAction.showToast({ message: `还剩 ${this.actions} 个行动点，把这个时段查完再推进`, duration: 1600 });
      return;
    }
    await this.svc.nextSlot();
    this.selected = '';
    this.msg = '';
    this.sync();
  }

  build() {
    Column() {
      Header({ title: SLOT_NAMES[this.slot], sub: `行动点 ${this.actions} / 2　·　问话 ${this.talkCount} 次　·　物证 ${this.clueCount} 件` })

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
          .onClick(() => {
            this.selected = this.selected === room.id ? '' : room.id;
            this.msg = '';
          })
        }, (room: Room) => room.id)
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
        Text(this.selected.length > 0 ? `你正站在「${roomName(this.selected)}」` : '点一个房间，站进去')
          .fontSize(11)
          .fontColor(this.selected.length > 0 ? Ink.gold : Ink.textFaint)
          .layoutWeight(1)
        if (this.selected.length > 0) {
          Text('搜查')
            .fontSize(12)
            .fontColor(this.actions > 0 ? '#FFF6EC' : Ink.textFaint)
            .padding({ left: 14, right: 14, top: 5, bottom: 5 })
            .borderRadius(14)
            .backgroundColor(this.actions > 0 ? Ink.red : Ink.panelSoft)
            .onClick(() => this.search())
        }
      }
      .width('100%')
      .margin({ top: 10 })

      Column() {
        Text(this.selected.length > 0 ? '这里的人' : '这一时段，在场的人')
          .fontSize(11)
          .fontColor(Ink.textFaint)
          .width('100%')
        Row({ space: 12 }) {
          ForEach(this.here(), (who: string) => {
            Column() {
              Image(charOf(who).avatar)
                .width(58)
                .height(58)
                .borderRadius(29)
                .backgroundColor(Ink.paper)
              Text(charOf(who).name)
                .fontSize(11)
                .fontColor(Ink.text)
                .margin({ top: 5 })
            }
            .onClick(() => router.pushUrl({
              url: 'pages/TalkPage',
              params: { who: who, slot: this.slot }
            }))
          }, (who: string) => who)
          if (this.here().length === 0) {
            Text('这里没有人。')
              .fontSize(12)
              .fontColor(Ink.textFaint)
          }
        }
        .width('100%')
        .margin({ top: 10 })

        if (this.msg.length > 0) {
          Text(this.msg)
            .fontSize(12)
            .fontColor(Ink.gold)
            .margin({ top: 10 })
            .width('100%')
        }

        Text('01:00，管理员在书库发现馆长。三名证人，一个报案人，一个不肯开口的保安。')
          .fontSize(12)
          .lineHeight(21)
          .fontColor(Ink.textDim)
          .margin({ top: 18 })
          .width('100%')

        Blank()

        Text(this.actions > 0 ? `还可以做 ${this.actions} 件事。问话与搜查都要花行动点。` : '这个时段的事做完了，推进时间吧。')
          .fontSize(11)
          .fontColor(Ink.textFaint)
          .width('100%')
          .margin({ top: 14 })
      }
      .width('100%')
      .padding(14)
      .margin({ top: 12 })
      .borderRadius(Metrics.radius)
      .backgroundColor(Ink.panel)
      .alignItems(HorizontalAlign.Start)

      Blank()

      Row({ space: 10 }) {
        Text('时间线')
          .fontSize(13)
          .fontColor(Ink.text)
          .layoutWeight(1)
          .height(44)
          .textAlign(TextAlign.Center)
          .borderRadius(22)
          .border({ width: 1, color: Ink.line })
          .onClick(() => router.pushUrl({ url: 'pages/TimelinePage' }))
        Text('证词本')
          .fontSize(13)
          .fontColor(Ink.text)
          .layoutWeight(1)
          .height(44)
          .textAlign(TextAlign.Center)
          .borderRadius(22)
          .border({ width: 1, color: Ink.line })
          .onClick(() => router.pushUrl({ url: 'pages/CluesPage' }))
        Text(this.slot >= 2 ? '指认' : '推进时间')
          .fontSize(13)
          .fontColor(this.slot >= 2 || this.actions === 0 ? '#FFF6EC' : Ink.textDim)
          .layoutWeight(1)
          .height(44)
          .textAlign(TextAlign.Center)
          .borderRadius(22)
          .backgroundColor(this.slot >= 2 || this.actions === 0 ? Ink.red : Ink.panelSoft)
          .onClick(() => this.next())
      }
      .width('100%')
      .margin({ top: 10, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14 })
    .backgroundColor(Ink.bg)
  }
}
