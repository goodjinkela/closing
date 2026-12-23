import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { ACCUSE_MIN_EVIDENCE, CHARS, EVIDENCES, charOf, evidenceById, isSilencedBy, keyEvidence, rebuttalLine } from '../model/CaseData';
import { Character, Evidence } from '../model/Types';
import { GameService } from '../service/GameService';
import { Ink, Metrics } from '../common/Theme';
import { Header, PrimaryBtn } from '../component/Widgets';

@Entry
@Component
struct AccusePage {
  @State selected: string[] = [];
  @State activeWho: string = '';
  @State silenced: string[] = [];
  @State evidences: Evidence[] = [];
  @State reply: string = '';
  @State note: string = '';
  @State busy: boolean = false;
  @State hitId: string = '';
  @State ready: boolean = false;
  private svc: GameService = GameService.get();

  async aboutToAppear(): Promise<void> {
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    this.evidences = EVIDENCES.filter((e: Evidence) => this.svc.state.hasClue(e.id));
      if (!(this.svc.state.slot === 2 && this.svc.state.actions === 0)) {
        router.back();
        return;
      }
    this.ready = true;
  }

  isActive(id: string): boolean {
    return this.activeWho === id && !this.has(this.silenced, id);
  }

  has(list: string[], id: string): boolean {
    return list.indexOf(id) >= 0;
  }

  toggle(c: Character): void {
    const id = c.id;
    if (this.has(this.selected, id)) {
      this.selected = this.selected.filter((x: string) => x !== id);
      this.silenced = this.silenced.filter((x: string) => x !== id);
      if (this.activeWho === id) {
        this.activeWho = this.selected.length > 0 ? this.selected[0] : '';
      }
    } else {
      if (this.selected.length >= 2) {
        promptAction.showToast({ message: '最多指认两个人：凶手和共犯', duration: 1600 });
        return;
      }
      this.selected = this.selected.concat([id]);
      this.activeWho = id;
      this.reply = '';
      this.note = '';
    }
  }

  avatarFor(c: Character): Resource {
    if (c.id === 'guard' && this.has(this.silenced, 'guard')) {
      return $r('app.media.av_killer');
    }
    return c.avatar;
  }

  async present(evidenceId: string): Promise<void> {
    if (this.activeWho.length === 0) {
      promptAction.showToast({ message: '先选一个正在反驳的人', duration: 1600 });
      return;
    }
    const target = this.activeWho;
    this.hitId = target;
    setTimeout(() => {
      this.hitId = '';
    }, 220);
    const text = await this.svc.presentEvidence(target, evidenceId);
    this.reply = text;
    const e = evidenceById(evidenceId);
    this.note = `向${charOf(this.activeWho).name}出示：${e === undefined ? '证物' : e.name}`;
    if (isSilencedBy(this.activeWho, evidenceId)) {
      if (!this.has(this.silenced, this.activeWho)) {
        this.silenced = this.silenced.concat([this.activeWho]);
      }
      const next = this.selected.find((x: string) => !this.has(this.silenced, x));
      if (next !== undefined) {
        this.activeWho = next;
      }
    } else {
      this.reply = `「${text}」`;
    }
  }

  allSilencedSelected(): boolean {
    if (this.selected.length === 0) {
      return false;
    }
    for (let i = 0; i < this.selected.length; i++) {
      if (!this.has(this.silenced, this.selected[i])) {
        return false;
      }
    }
    return true;
  }

  selectedHasInnocent(): boolean {
    return this.has(this.selected, 'painter') || this.has(this.selected, 'reporter');
  }

  async submit(): Promise<void> {
    if (this.selected.length === 0 || this.busy) {
      return;
    }
    if (!this.selectedHasInnocent() && !this.allSilencedSelected()) {
      promptAction.showToast({ message: '他们还在反驳，先出示关键证物让他们无话可说', duration: 1800 });
      return;
    }
    this.busy = true;
    const ending = await this.svc.accuse(this.selected);
    this.busy = false;
    router.replaceUrl({ url: 'pages/EndingPage', params: { ending: ending } });
  }

  build() {
    Column() {
      Header({ title: '指认', sub: '选出凶手与共犯，再出示证物让他们无话可说' })

      Scroll() {
        Column() {
          Text('谁')
            .fontSize(11)
            .fontColor(Ink.textFaint)
            .width('100%')
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(CHARS, (c: Character) => {
              Column() {
                Image(this.avatarFor(c))
                  .width(64)
                  .height(64)
                  .borderRadius(32)
                  .border({
                    width: 2,
                    color: this.activeWho === c.id ? Ink.gold : (this.has(this.selected, c.id) ? Ink.red : '#00000000')
                  })
                  .opacity(this.selected.length === 0 || this.has(this.selected, c.id) ? 1 : 0.45)
                  .scale({ x: this.hitId === c.id ? 1.12 : 1, y: this.hitId === c.id ? 1.12 : 1 })
                  .animation({ duration: 170 })
                Text(c.name)
                  .fontSize(11)
                  .fontColor(this.has(this.selected, c.id) ? Ink.gold : Ink.textDim)
                  .margin({ top: 5 })
                if (this.has(this.selected, c.id)) {
                  Text(this.has(this.silenced, c.id) ? '无话可说' : '反驳中')
                    .fontSize(9)
                    .fontColor(this.has(this.silenced, c.id) ? Ink.gold : Ink.red)
                }
              }
              .width('25%')
              .margin({ top: 10 })
              .onClick(() => this.toggle(c))
            }, (c: Character) => c.id)
          }
          .width('100%')

          Text('最多选两人。只选一人也能指认，但结局会不一样。')
            .fontSize(11)
            .fontColor(Ink.textFaint)
            .margin({ top: 8 })
            .width('100%')

          if (this.selected.length > 0) {
            Text('他们的反驳')
              .fontSize(11)
              .fontColor(Ink.textFaint)
              .margin({ top: 20 })
              .width('100%')
            ForEach(this.selected, (id: string) => {
              Column() {
                Row() {
                  Image(this.avatarFor(charOf(id)))
                    .width(40)
                    .height(40)
                    .borderRadius(20)
                    .backgroundColor(Ink.paper)
                    .scale({ x: this.hitId === id ? 1.12 : 1, y: this.hitId === id ? 1.12 : 1 })
                    .animation({ duration: 170 })
                  Column() {
                    Row() {
                      Text(charOf(id).name)
                        .fontSize(13)
                        .fontColor(Ink.text)
                      Text(this.has(this.silenced, id) ? ' · 无话可说' : ' · 反驳')
                        .fontSize(11)
                        .fontColor(this.has(this.silenced, id) ? Ink.gold : Ink.red)
                    }
                    Text(rebuttalLine(id))
                      .fontSize(12)
                      .lineHeight(20)
                      .fontColor(Ink.textDim)
                      .margin({ top: 3 })
                      .width('100%')
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 10 })
                }
                .width('100%')
              }
              .padding(11)
              .margin({ top: 8 })
              .borderRadius(Metrics.radiusSmall)
              .backgroundColor(this.isActive(id) ? Ink.panelSoft : Ink.panel)
              .border({ width: 1, color: this.isActive(id) ? Ink.gold : Ink.line })
              .animation({ duration: 180 })
              .onClick(() => {
                if (!this.has(this.silenced, id)) {
                  this.activeWho = id;
                  this.reply = '';
                  this.note = '';
                }
              })
            }, (id: string) => id)

            if (this.reply.length > 0) {
              Text(this.reply)
                .fontSize(13)
                .lineHeight(22)
                .fontColor(Ink.text)
                .margin({ top: 10 })
                .width('100%')
                .padding(11)
                .borderRadius(Metrics.radiusSmall)
                .backgroundColor(Ink.panelSoft)
            }
            if (this.note.length > 0) {
              Text(this.note)
                .fontSize(11)
                .fontColor(Ink.gold)
                .margin({ top: 6 })
                .width('100%')
            }

            Text(this.activeWho.length > 0 ? `向${charOf(this.activeWho).name}出示证物` : '选择一位正在反驳的人')
              .fontSize(11)
              .fontColor(Ink.textFaint)
              .margin({ top: 18 })
              .width('100%')
            if (this.evidences.length === 0) {
              Text('还没有找到任何证物。')
                .fontSize(12)
                .fontColor(Ink.textFaint)
                .margin({ top: 8 })
                .width('100%')
            } else {
              Scroll() {
                Row({ space: 8 }) {
                  ForEach(this.evidences, (e: Evidence) => {
                    Column() {
                      Image(e.image)
                        .width(48)
                        .height(48)
                        .objectFit(ImageFit.Contain)
                      Text(e.name)
                        .fontSize(10)
                        .fontColor(Ink.text)
                        .margin({ top: 3 })
                    }
                    .width(72)
                    .padding(6)
                    .borderRadius(Metrics.radiusSmall)
                    .backgroundColor(Ink.panel)
                    .border({ width: 1, color: Ink.line })
                    .onClick(() => this.present(e.id))
                  }, (e: Evidence) => e.id)
                }
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .width('100%')
            }
          }
        }
        .width('100%')
        .height('100%')
        .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Start)
        .opacity(this.ready ? 1 : 0)
        .translate({ y: this.ready ? 0 : 14 })
        .animation({ duration: 260 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      PrimaryBtn({
        label: '说出你的结论',
        usable: this.selected.length > 0,
        onTap: () => this.submit()
      })
      .margin({ left: Metrics.pad, right: Metrics.pad, bottom: 14 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
