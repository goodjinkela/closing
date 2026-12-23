import { router } from '@kit.ArkUI';
import { Ink, Metrics } from '../common/Theme';
import { GhostBtn, PrimaryBtn } from '../component/Widgets';

@Entry
@Component
struct GuidePage {
  @State shown: boolean = false;
  private steps: string[] = [
    '点平面图上的房间，才会看到这个时段谁在里面；再点「搜查」找物证，放进下方「证物栏」。',
    '夜里分 21:00、23:00、01:00 三个时段，每个时段只有 3 次行动。搜查、问话、对质各消耗 1 次，提前进入下一时段会作废剩余次数。',
    '点嫌疑人头像问话，只用当前时段的问题。人物会随时间段移动到不同房间。',
    '把证词摆进时间线，发现矛盾后点「对质」，消耗 1 次行动。',
    '在问话页，把证物拖到对方头像上，或直接点下方证物出示，听对方回应。',
    '最后一个时段（01:00）的行动全部用完后，「我已经知道真相了！！」按钮亮起。先选主谋，再选帮凶（只选一人也可以），把关键证物点进下方空位，点「说出你的结论」直接进入结局。'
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
