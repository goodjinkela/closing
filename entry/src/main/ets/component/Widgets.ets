import { router } from '@kit.ArkUI';
import { Ink, Metrics } from '../common/Theme';

@Component
export struct Header {
  @Prop title: string = '';
  @Prop sub: string = '';
  @Prop showBack: boolean = true;
  onBack: () => void = () => {
    router.back();
  };

  build() {
    Row() {
      if (this.showBack) {
        Text('‹')
          .fontSize(34)
          .fontColor(Ink.text)
          .width(36)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => this.onBack())
      }
      Column() {
        Text(this.title)
          .fontSize(20)
          .fontColor(Ink.text)
          .fontWeight(FontWeight.Medium)
        if (this.sub.length > 0) {
          Text(this.sub)
            .fontSize(12)
            .fontColor(Ink.textDim)
            .margin({ top: 3 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 8, right: Metrics.pad, top: 6, bottom: 10 })
    .alignItems(VerticalAlign.Center)
  }
}

@Component
export struct TagChip {
  @Prop label: string = '';
  @Prop tone: number = 0;

  build() {
    Text(this.label)
      .fontSize(11)
      .fontColor(this.tone === 0 ? Ink.inkSoft : (this.tone === 1 ? Ink.red : Ink.gold))
      .padding({ left: 7, right: 7, top: 2, bottom: 2 })
      .borderRadius(4)
      .backgroundColor(this.tone === 0 ? '#00000000' : (this.tone === 1 ? '#F3DCD6' : '#F4EAD0'))
  }
}

@Component
export struct PrimaryBtn {
  @Prop label: string = '';
  @Prop usable: boolean = true;
  onTap: () => void = () => {
  };

  build() {
    Text(this.label)
      .fontSize(16)
      .fontColor(this.usable ? '#FFF6EC' : Ink.textFaint)
      .fontWeight(FontWeight.Medium)
      .textAlign(TextAlign.Center)
      .width('100%')
      .height(50)
      .borderRadius(25)
      .backgroundColor(this.usable ? Ink.red : Ink.panelSoft)
      .onClick(() => {
        if (this.usable) {
          this.onTap();
        }
      })
  }
}

@Component
export struct GhostBtn {
  @Prop label: string = '';
  @Prop usable: boolean = true;
  onTap: () => void = () => {
  };

  build() {
    Text(this.label)
      .fontSize(15)
      .fontColor(this.usable ? Ink.text : '#9A9085')
      .textAlign(TextAlign.Center)
      .width('100%')
      .height(46)
      .borderRadius(23)
      .backgroundColor(this.usable ? '#00000000' : '#26221F')
      .border({ width: 1, color: this.usable ? Ink.line : '#4A443E' })
      .opacity(this.usable ? 1 : 0.9)
      .onClick(() => {
        if (this.usable) {
          this.onTap();
        }
      })
  }
}
