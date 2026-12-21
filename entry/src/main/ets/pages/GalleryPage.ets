import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { ENDINGS } from '../model/CaseData';
import { Ending } from '../model/Types';
import { GameService } from '../service/GameService';
import { Ink, Metrics } from '../common/Theme';
import { Header } from '../component/Widgets';

@Entry
@Component
struct GalleryPage {
  @State unlocked: string[] = [];
  @State shown: boolean = false;
  private svc: GameService = GameService.get();

  async aboutToAppear(): Promise<void> {
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    this.unlocked = this.svc.unlocked.slice();
    setTimeout(() => {
      this.shown = true;
    }, 60);
  }

  build() {
    Column() {
      Header({
        title: '结局图鉴',
        sub: `已收 ${this.unlocked.length} / ${ENDINGS.length} 个结局`,
        onBack: () => {
          if (Number(router.getLength()) <= 1) {
            router.replaceUrl({ url: 'pages/Index' });
          } else {
            router.back();
          }
        }
      })

      Scroll() {
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          // 卡片区淡入
          ForEach(ENDINGS, (e: Ending) => {
            Column() {
              if (this.unlocked.indexOf(e.id) >= 0) {
                Column() {
                  Text(e.title)
                    .fontSize(20)
                    .fontColor(Ink.ink)
                    .fontWeight(FontWeight.Medium)
                  Text(e.sub)
                    .fontSize(11)
                    .fontColor(Ink.inkSoft)
                    .margin({ top: 4 })
                  Text(e.text)
                    .fontSize(12)
                    .lineHeight(19)
                    .fontColor(Ink.inkSoft)
                    .maxLines(4)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 8 })
                  Blank()
                }
                .alignItems(HorizontalAlign.Start)
                .width('100%')
                .height('100%')
                .padding(12)
                .borderRadius(Metrics.radiusSmall)
                .backgroundColor(Ink.paper)
              } else {
                Column() {
                  Text('？')
                    .fontSize(24)
                    .fontColor(Ink.textFaint)
                  Blank()
                }
                .alignItems(HorizontalAlign.Start)
                .width('100%')
                .height('100%')
                .padding(12)
                .borderRadius(Metrics.radiusSmall)
                .border({ width: 1, color: Ink.line })
              }
            }
            .width('48.5%')
            .height(172)
            .margin({ top: 10 })
          }, (e: Ending) => e.id)
        }
        .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 20 })
        .opacity(this.shown ? 1 : 0)
        .translate({ y: this.shown ? 0 : 16 })
        .animation({ duration: 420 })
      }
      .layoutWeight(1)

      Text('同一个开头，四种结局。')
        .fontSize(11)
        .fontColor(Ink.textFaint)
        .margin({ bottom: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
