import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { CHARS } from '../model/CaseData';
import { Character } from '../model/Types';
import { Conflict } from '../model/Types';
import { GameService } from '../service/GameService';
import { Ink, Metrics } from '../common/Theme';
import { Header, PrimaryBtn } from '../component/Widgets';

@Entry
@Component
struct AccusePage {
  @State killer: string = '';
  @State reason: string = '';
  @State conflicts: Conflict[] = [];
  @State busy: boolean = false;
  private svc: GameService = GameService.get();

  async aboutToAppear(): Promise<void> {
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    this.conflicts = this.svc.currentConflicts();
  }

  async submit(): Promise<void> {
    if (this.killer.length === 0 || this.reason.length === 0 || this.busy) {
      return;
    }
    this.busy = true;
    const ending = await this.svc.accuse(this.killer, this.reason);
    this.busy = false;
    router.replaceUrl({ url: 'pages/EndingPage', params: { ending: ending } });
  }

  build() {
    Column() {
      Header({ title: '指认', sub: '选一个人，再选一条你站得住的矛盾' })

      Column() {
        Column() {
          Text('谁')
            .fontSize(11)
            .fontColor(Ink.textFaint)
            .width('100%')
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(CHARS, (c: Character) => {
              Column() {
                Image(c.avatar)
                  .width(64)
                  .height(64)
                  .borderRadius(32)
                  .border({ width: 2, color: this.killer === c.id ? Ink.red : '#00000000' })
                  .opacity(this.killer.length === 0 || this.killer === c.id ? 1 : 0.45)
                Text(c.name)
                  .fontSize(11)
                  .fontColor(this.killer === c.id ? Ink.gold : Ink.textDim)
                  .margin({ top: 5 })
              }
              .width('33%')
              .margin({ top: 10 })
              .onClick(() => {
                this.killer = c.id;
              })
            }, (c: Character) => c.id)
            Column() {
              Image($r('app.media.av_eye'))
                .width(64)
                .height(64)
                .borderRadius(32)
                .border({ width: 2, color: this.killer === 'eye' ? Ink.red : '#00000000' })
                .opacity(this.killer.length === 0 || this.killer === 'eye' ? 1 : 0.45)
              Text('全知之眼')
                .fontSize(11)
                .fontColor(this.killer === 'eye' ? Ink.gold : Ink.textDim)
                .margin({ top: 5 })
            }
            .width('33%')
            .margin({ top: 10 })
            .onClick(() => {
              this.killer = 'eye';
            })
          }
          .width('100%')

          Text('为什么')
            .fontSize(11)
            .fontColor(Ink.textFaint)
            .width('100%')
            .margin({ top: 22 })
          ForEach(this.conflicts, (c: Conflict) => {
            Column() {
              Text(c.title)
                .fontSize(14)
                .fontColor(Ink.text)
                .width('100%')
              Text(c.detail)
                .fontSize(12)
                .lineHeight(20)
                .fontColor(Ink.textDim)
                .margin({ top: 4 })
                .width('100%')
            }
            .padding(12)
            .margin({ top: 8 })
            .borderRadius(Metrics.radiusSmall)
            .backgroundColor(this.reason === c.id ? '#2E3A2A22' : Ink.panel)
            .border({ width: 1, color: this.reason === c.id ? Ink.gold : Ink.line })
            .onClick(() => {
              this.reason = c.id;
            })
          }, (c: Conflict) => c.id)
          if (this.conflicts.length === 0) {
            Text('还没有能拿得出手的矛盾，回时间线再摆一摆。')
              .fontSize(12)
              .fontColor(Ink.textFaint)
              .margin({ top: 10 })
          }
        }
        .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)

      PrimaryBtn({
        label: '说出你的结论',
        usable: this.killer.length > 0 && this.reason.length > 0,
        onTap: () => this.submit()
      })
      .margin({ left: Metrics.pad, right: Metrics.pad, bottom: 14 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
