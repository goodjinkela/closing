import { router } from '@kit.ArkUI';
import { Ink, Metrics } from '../common/Theme';
import { GhostBtn, PrimaryBtn } from '../component/Widgets';

@Entry
@Component
struct GuidePage {
  @State shown: boolean = false;
  private steps: string[] = [
    '点平面图上的房间，再点「搜查」，找到物证。物证会放进下方的「证物栏」。',
    '点嫌疑人头像进入问话，听他们说什么。拿到至少 4 件物证后，底部的「我已经知道真相了！！」按钮才会亮起。',
    '下方可以在「证物栏 / 时间线 / 证词」之间切换。把证词摆进时间线，可以查看矛盾。',
    '在问话页或指认页，把证物拖到对方头像上，或直接点证物出示。正确的证物能让对方无话可说。',
    '点「我已经知道真相了！！」后，选出凶手，最多再选一名共犯。听完反驳，出示关键证物，再提交结论。'
  ];

  aboutToAppear(): void {
    setTimeout(() => {
      this.shown = true;
    }, 60);
  }

  build() {
    Column() {
      Column() {
        Text('玩法说明')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(Ink.paper)
          .width('100%')

        Scroll() {
          Column() {
            ForEach(this.steps, (step: string, index: number) => {
              Row() {
                Text(`${index + 1}`)
                  .width(28)
                  .height(28)
                  .textAlign(TextAlign.Center)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Ink.ink)
                  .backgroundColor(Ink.gold)
                  .borderRadius(14)
                Text(step)
                  .fontSize(14)
                  .lineHeight(23)
                  .fontColor(Ink.text)
                  .margin({ left: 12 })
                  .layoutWeight(1)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
              .padding({ top: 12, bottom: 12 })
              .border({ width: { bottom: 1 }, color: Ink.line })
            }, (step: string, index: number) => `${index}`)
          }
          .width('100%')
        }
        .layoutWeight(1)
        .width('100%')
        .margin({ top: 18 })
        .scrollBar(BarState.Off)

        PrimaryBtn({
          label: '开始调查',
          onTap: () => router.replaceUrl({ url: 'pages/MapPage' })
        })
        GhostBtn({
          label: '返回首页',
          onTap: () => router.back()
        })
        .margin({ top: 10 })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 24, right: 24, top: 48, bottom: 28 })
      .alignItems(HorizontalAlign.Start)
      .opacity(this.shown ? 1 : 0)
      .translate({ y: this.shown ? 0 : 16 })
      .animation({ duration: 360 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
