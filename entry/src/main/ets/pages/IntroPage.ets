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
      return '第一夜';
    }
    if (this.page === 1) {
      return '你的身份';
    }
    return '案件经过';
  }

  body(): string {
    if (this.page === 0) {
      return '新馆开馆第一晚，外面下着暴雨。\n\n二十一点闭馆钟响后，馆里只剩下四名借阅者和馆长。雨太大，谁都没有离开。';
    }
    if (this.page === 1) {
      return '你是守在图书馆里的天使，馆里的人看不见你。\n\n你可以进入每个房间查看东西，也可以听嫌疑人说话。天亮前警察才会来，在那之前只有你能查清这一夜发生了什么。';
    }
    return '二十一点，书库的门被推开。馆长倒在书架旁，身边有一把裁纸刀。\n\n二十三点全馆停电，监控缺失了十二分钟。\n\n天亮前警察才会到。四名嫌疑人：保安、图书管理员、画家、记者。\n\n找出凶手，以及帮他补上漏洞的人。';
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
        router.replaceUrl({ url: 'pages/GuidePage' });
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
        Row() {
          Text('闭馆之后')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(Ink.paper)
          Blank()
          Text(`${this.page + 1} / 3`)
            .fontSize(12)
            .fontColor(Ink.textFaint)
        }
        .width('100%')

        Text(this.title())
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor(Ink.text)
          .margin({ top: 46 })
          .width('100%')

        Text(this.body())
          .fontSize(15)
          .lineHeight(28)
          .fontColor(Ink.textDim)
          .margin({ top: 18 })
          .width('100%')
          .textAlign(TextAlign.Start)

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
      .padding({ left: 24, right: 24, top: 48, bottom: 28 })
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
