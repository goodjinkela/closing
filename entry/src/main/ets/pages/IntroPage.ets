import { router } from '@kit.ArkUI';
import { Ink, Metrics } from '../common/Theme';
import { GhostBtn, PrimaryBtn } from '../component/Widgets';

@Entry
@Component
struct IntroPage {
  @State page: number = 0;
  @State fading: boolean = false;

  title(): string {
    if (this.page === 0) {
      return '闭馆之后';
    }
    if (this.page === 1) {
      return '为什么是你';
    }
    return '一桩命案';
  }

  body(): string {
    if (this.page === 0) {
      return '新馆开张第一夜，暴雨封住了回城的路。\n\n二十一点闭馆钟响后，馆里只剩下四名借阅者和一位馆长。没有人离开。';
    }
    if (this.page === 1) {
      return '你是这座图书馆穹顶下的守护天使。\n\n别人看不见你，但你看得见每一盏灯、每一扇门、每一个人留下的痕迹。\n\n天亮之前，只有你能把这一夜拼起来。';
    }
    return '21:00，书库的门被推开。馆长倒在书架旁，胸口插着一把裁纸刀。\n\n23:00 全馆停电，监控黑了十二分钟。\n\n天亮前警察才会赶到。四名嫌疑人：保安、图书管理员、画家、记者。\n\n找出凶手——还有替他补上漏洞的那个人。';
  }

  next(): void {
    if (this.fading) {
      return;
    }
    this.fading = true;
    setTimeout(() => {
      if (this.page < 2) {
        this.page += 1;
        this.fading = false;
      } else {
        router.replaceUrl({ url: 'pages/MapPage' });
      }
    }, 150);
  }

  prev(): void {
    if (this.fading || this.page === 0) {
      return;
    }
    this.fading = true;
    setTimeout(() => {
      this.page -= 1;
      this.fading = false;
    }, 150);
  }

  build() {
    Column() {
      Column() {
        Text('闭 馆 之 后')
          .fontSize(11)
          .letterSpacing(3)
          .fontColor(Ink.gold)
        Text(this.page === 0 ? '序' : (this.page === 1 ? '你' : '案'))
          .fontSize(56)
          .fontWeight(FontWeight.Bold)
          .fontColor(Ink.paper)
          .margin({ top: 18 })
        Text(this.title())
          .fontSize(22)
          .fontColor(Ink.text)
          .margin({ top: 10 })
        Text(this.body())
          .fontSize(15)
          .lineHeight(28)
          .fontColor(Ink.textDim)
          .margin({ top: 26 })
          .width('100%')
          .textAlign(TextAlign.Start)

        Row() {
          ForEach([0, 1, 2], (i: number) => {
            Text('')
              .width(20)
              .height(3)
              .borderRadius(2)
              .backgroundColor(i === this.page ? Ink.gold : Ink.line)
              .margin({ right: 6 })
          }, (i: number) => `${i}`)
        }
        .margin({ top: 30 })

        Blank()

        PrimaryBtn({
          label: this.page < 2 ? '继续' : '走进图书馆',
          onTap: () => this.next()
        })
        if (this.page > 0) {
          GhostBtn({
            label: '上一页',
            onTap: () => this.prev()
          })
          .margin({ top: 10 })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 28, right: 28, top: 90, bottom: 28 })
      .alignItems(HorizontalAlign.Start)
      .opacity(this.fading ? 0 : 1)
      .translate({ y: this.fading ? 14 : 0 })
      .animation({ duration: 180 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
