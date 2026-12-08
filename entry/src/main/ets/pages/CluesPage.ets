import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { charOf, EVIDENCES, roomName } from '../model/CaseData';
import { Claim, Evidence } from '../model/Types';
import { GameService } from '../service/GameService';
import { knownClaims } from '../domain/CaseEngine';
import { Ink, Metrics } from '../common/Theme';
import { Header, TagChip } from '../component/Widgets';

@Entry
@Component
struct CluesPage {
  @State evidences: Evidence[] = [];
  @State claims: Claim[] = [];
  private svc: GameService = GameService.get();

  async aboutToAppear(): Promise<void> {
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    this.sync();
  }

  onPageShow(): void {
    this.sync();
  }

  sync(): void {
    this.evidences = EVIDENCES.filter((e: Evidence) => this.svc.state.hasClue(e.id));
    this.claims = knownClaims(this.svc.state);
  }

  build() {
    Column() {
      Header({ title: '证词本', sub: `物证 ${this.evidences.length} 件　·　证词 ${this.claims.length} 条` })

      Scroll() {
        Column() {
          Text('物证')
            .fontSize(11)
            .fontColor(Ink.textFaint)
            .width('100%')
          if (this.evidences.length === 0) {
            Text('还没有搜查过任何房间。')
              .fontSize(13)
              .fontColor(Ink.textFaint)
              .margin({ top: 10 })
          }
          ForEach(this.evidences, (e: Evidence) => {
            Column() {
              Row() {
                Text(e.name)
                  .fontSize(15)
                  .fontColor(Ink.ink)
                  .fontWeight(FontWeight.Medium)
                Blank()
                Text(`${e.slot === 0 ? '21:00' : (e.slot === 1 ? '23:00' : '01:00')} · ${roomName(e.room)}`)
                  .fontSize(11)
                  .fontColor(Ink.inkSoft)
              }
              .width('100%')
              Text(e.text)
                .fontSize(13)
                .lineHeight(22)
                .fontColor(Ink.inkSoft)
                .margin({ top: 6 })
                .width('100%')
            }
            .padding(12)
            .margin({ top: 10 })
            .borderRadius(Metrics.radiusSmall)
            .backgroundColor(Ink.paper)
          }, (e: Evidence) => e.id)

          Text('证词')
            .fontSize(11)
            .fontColor(Ink.textFaint)
            .width('100%')
            .margin({ top: 22 })
          ForEach(this.claims, (c: Claim) => {
            Column() {
              Row() {
                Text(charOf(c.who).name)
                  .fontSize(12)
                  .fontColor(Ink.red)
                TagChip({ label: c.tag, tone: 2 })
                Blank()
                Text(`${c.slot === 0 ? '21:00' : (c.slot === 1 ? '23:00' : '01:00')}`)
                  .fontSize(11)
                  .fontColor(Ink.inkSoft)
              }
              .width('100%')
              Text(c.text)
                .fontSize(13)
                .lineHeight(23)
                .fontColor(Ink.ink)
                .margin({ top: 5 })
                .width('100%')
            }
            .padding(12)
            .margin({ top: 10 })
            .borderRadius(Metrics.radiusSmall)
            .backgroundColor(Ink.paper)
          }, (c: Claim) => c.id)
        }
        .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
