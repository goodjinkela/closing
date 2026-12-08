import { router } from '@kit.ArkUI';
import { ENDINGS } from '../model/CaseData';
import { Ending } from '../model/Types';
import { Ink, Metrics } from '../common/Theme';
import { GhostBtn, PrimaryBtn } from '../component/Widgets';

interface EndingParams {
  ending: string;
}

@Entry
@Component
struct EndingPage {
  @State endingId: string = 'truth';
  private ending: Ending = ENDINGS[0];

  aboutToAppear(): void {
    const params = router.getParams() as EndingParams;
    this.endingId = params.ending ?? 'truth';
    const found = ENDINGS.find((e: Ending) => e.id === this.endingId);
    if (found !== undefined) {
      this.ending = found;
    }
  }

  build() {
    Column() {
      Blank()
      Text('结 局')
        .fontSize(11)
        .letterSpacing(4)
        .fontColor(Ink.gold)
      Text(this.ending.title)
        .fontSize(52)
        .fontWeight(FontWeight.Bold)
        .fontColor(Ink.paper)
        .letterSpacing(6)
        .margin({ top: 10 })
      Text(this.ending.sub)
        .fontSize(13)
        .fontColor(Ink.textDim)
        .margin({ top: 8 })

      Text(this.ending.text)
        .fontSize(15)
        .lineHeight(28)
        .fontColor(Ink.text)
        .margin({ top: 30, left: 30, right: 30 })
        .textAlign(TextAlign.Center)

      Blank()

      Column() {
        PrimaryBtn({
          label: '回到首页',
          onTap: () => router.clear()
        })
        GhostBtn({
          label: '结局图鉴',
          onTap: () => router.replaceUrl({ url: 'pages/GalleryPage' })
        })
        .margin({ top: 12 })
      }
      .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
