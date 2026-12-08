import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { charOf, talkLine } from '../model/CaseData';
import { Claim } from '../model/Types';
import { GameService } from '../service/GameService';
import { Ink, Metrics } from '../common/Theme';
import { Header, PrimaryBtn, TagChip } from '../component/Widgets';

interface TalkParams {
  who: string;
  slot: number;
}

@Entry
@Component
struct TalkPage {
  @State who: string = 'guard';
  @State line: string = '';
  @State claims: Claim[] = [];
  @State note: string = '';
  @State spent: boolean = false;
  private svc: GameService = GameService.get();

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as TalkParams;
    this.who = params.who;
    this.line = talkLine(this.who, this.svc.state.slot);
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    const res = await this.svc.talk(this.who);
    this.claims = res.claims;
    this.note = res.ok && res.message.indexOf('记下了') >= 0 ? '行动点 -1' : res.message;
    this.spent = res.ok;
  }

  build() {
    Column() {
      Header({ title: charOf(this.who).name, sub: charOf(this.who).role })

      Scroll() {
        Column() {
          Column() {
            Image(charOf(this.who).portrait)
              .width('100%')
              .height(300)
              .objectFit(ImageFit.Contain)
          }
          .width('100%')
          .height(320)
          .borderRadius(Metrics.radius)
          .backgroundColor('#FFFFFF')
          .clip(true)

          Text(this.line)
            .fontSize(16)
            .lineHeight(28)
            .fontColor(Ink.text)
            .margin({ top: 16 })
            .width('100%')

          if (this.claims.length > 0) {
            Text('他说的')
              .fontSize(11)
              .fontColor(Ink.textFaint)
              .margin({ top: 18 })
              .width('100%')
            ForEach(this.claims, (c: Claim) => {
              Column() {
                Row() {
                  TagChip({ label: c.tag, tone: 0 })
                  Blank()
                  Text(`${c.slot === 0 ? '21:00' : (c.slot === 1 ? '23:00' : '01:00')}`)
                    .fontSize(11)
                    .fontColor(Ink.inkSoft)
                }
                .width('100%')
                Text(c.text)
                  .fontSize(14)
                  .lineHeight(24)
                  .fontColor(Ink.ink)
                  .margin({ top: 6 })
                  .width('100%')
              }
              .padding(12)
              .borderRadius(Metrics.radiusSmall)
              .backgroundColor(Ink.paper)
              .margin({ top: 10 })
            }, (c: Claim) => c.id)
          } else {
            Text('他没有说出新的东西。')
              .fontSize(13)
              .fontColor(Ink.textFaint)
              .margin({ top: 16 })
              .width('100%')
          }

          Text(this.note)
            .fontSize(12)
            .fontColor(Ink.gold)
            .margin({ top: 12 })
            .width('100%')
        }
        .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      PrimaryBtn({
        label: '回到平面图',
        onTap: () => router.back()
      })
      .margin({ left: Metrics.pad, right: Metrics.pad, bottom: 14 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
