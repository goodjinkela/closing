import { router } from '@kit.ArkUI';
import { ENDINGS } from '../model/CaseData';
import { Ending } from '../model/Types';
import { GameService } from '../service/GameService';
import { Ink, Metrics } from '../common/Theme';
import { GhostBtn, PrimaryBtn } from '../component/Widgets';

interface EndingParams {
  ending: string;
}

@Entry
@Component
struct EndingPage {
  @State endingId: string = 'truth';
  @State text: string = '';
  @State accused: string[] = [];
  @State shown: boolean = false;
  private ending: Ending = ENDINGS[0];
  private svc: GameService = GameService.get();

  aboutToAppear(): void {
    const params = router.getParams() as EndingParams;
    this.endingId = params.ending ?? 'truth';
    const found = ENDINGS.find((e: Ending) => e.id === this.endingId);
    if (found !== undefined) {
      this.ending = found;
    }
    this.text = this.ending.text;
    this.accused = this.svc.state.accused.length > 0 ? this.svc.state.accused.split(',') : [];
    setTimeout(() => {
      this.shown = true;
    }, 80);
  }

  isGuardPinned(): boolean {
    return this.accused.indexOf('guard') >= 0;
  }

  build() {
    Column() {
      Blank()
      Column() {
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

        if (this.accused.length > 0) {
          Row({ space: 14 }) {
            ForEach(this.accused, (id: string) => {
              Column() {
                Image(id === 'guard' ? $r('app.media.av_killer') :
                  (id === 'librarian' ? $r('app.media.av_librarian') :
                    (id === 'painter' ? $r('app.media.av_painter') : $r('app.media.av_reporter'))))
                  .width(54)
                  .height(54)
                  .borderRadius(27)
                  .border({ width: 2, color: id === 'guard' ? Ink.red : Ink.line })
                  .backgroundColor(Ink.paper)
                Text(id === 'guard' ? '保安' : (id === 'librarian' ? '图书管理员' : (id === 'painter' ? '画家' : '记者')))
                  .fontSize(11)
                  .fontColor(Ink.textDim)
                  .margin({ top: 5 })
              }
            }, (id: string) => id)
          }
          .margin({ top: 22 })
        }

        Text(this.text)
          .fontSize(15)
          .lineHeight(28)
          .fontColor(Ink.text)
          .margin({ top: 26, left: 30, right: 30 })
          .textAlign(TextAlign.Center)
      }
      .opacity(this.shown ? 1 : 0)
      .translate({ y: this.shown ? 0 : 20 })
      .animation({ duration: 620 })

      Blank()

      Column() {
        PrimaryBtn({
          label: '回到首页',
          onTap: () => {
            router.clear();
            router.replaceUrl({ url: 'pages/Index' });
          }
        })
        GhostBtn({
          label: '结局图鉴',
          onTap: () => router.replaceUrl({ url: 'pages/GalleryPage' })
        })
        .margin({ top: 12 })
      }
      .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 20 })
      .opacity(this.shown ? 1 : 0)
      .translate({ y: this.shown ? 0 : 16 })
      .animation({ duration: 420, delay: 300 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
