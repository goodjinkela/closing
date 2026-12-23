import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { CHARS, EVIDENCES, charOf, evidenceById } from '../model/CaseData';
import { Character, Evidence } from '../model/Types';
import { GameService } from '../service/GameService';
import { Ink, Metrics } from '../common/Theme';
import { Header, PrimaryBtn } from '../component/Widgets';

@Entry
@Component
struct AccusePage {
  @State selected: string[] = [];
  @State evidenceSlots: string[] = [];
  @State evidences: Evidence[] = [];
  @State busy: boolean = false;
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

  has(list: string[], id: string): boolean {
    return list.indexOf(id) >= 0;
  }

  makeSlots(count: number): string[] {
    const slots: string[] = [];
    for (let i = 0; i < count; i++) {
      slots.push('');
    }
    return slots;
  }

  toggle(c: Character): void {
    const id = c.id;
    if (this.has(this.selected, id)) {
      const remaining = this.selected.filter((x: string) => x !== id);
      this.selected = remaining;
      this.evidenceSlots = this.makeSlots(remaining.length);
    } else {
      if (this.selected.length >= 2) {
        promptAction.showToast({ message: '最多指认两人：主谋和帮凶', duration: 1600 });
        return;
      }
      this.selected = this.selected.concat([id]);
      this.evidenceSlots = this.makeSlots(this.selected.length);
    }
  }

  roleOf(index: number): string {
    if (this.selected.length === 1) {
      return '嫌疑人';
    }
    return index === 0 ? '主谋' : '帮凶';
  }

  fillSlot(evidenceId: string): void {
    if (this.selected.length === 0) {
      promptAction.showToast({ message: '先选出主谋和帮凶', duration: 1600 });
      return;
    }
    if (this.has(this.evidenceSlots, evidenceId)) {
      promptAction.showToast({ message: '这件证物已经放进去了', duration: 1600 });
      return;
    }
    const idx = this.evidenceSlots.indexOf('');
    if (idx < 0) {
      promptAction.showToast({ message: '空位已满，点击已填的证物可以清除', duration: 1600 });
      return;
    }
    const slots = this.evidenceSlots.slice();
    slots[idx] = evidenceId;
    this.evidenceSlots = slots;
  }

  clearSlot(index: number): void {
    if (index < 0 || index >= this.evidenceSlots.length) {
      return;
    }
    if (this.evidenceSlots[index].length === 0) {
      return;
    }
    const slots = this.evidenceSlots.slice();
    slots[index] = '';
    this.evidenceSlots = slots;
  }

  slotEvidence(index: number): Evidence | undefined {
    if (index < 0 || index >= this.evidenceSlots.length) {
      return undefined;
    }
    const id = this.evidenceSlots[index];
    if (id.length === 0) {
      return undefined;
    }
    return evidenceById(id);
  }

  slotImage(index: number): Resource {
    const e = this.slotEvidence(index);
    return e === undefined ? $r('app.media.av_killer') : e.image;
  }

  slotName(index: number): string {
    const e = this.slotEvidence(index);
    return e === undefined ? '' : e.name;
  }

  slotRole(index: number): string {
    if (this.selected.length <= 1) {
      return '关键证物';
    }
    return index === 0 ? '主谋的关键证物' : '帮凶的关键证物';
  }

  allEvidencePlaced(): boolean {
    if (this.selected.length === 0 || this.evidenceSlots.length !== this.selected.length) {
      return false;
    }
    for (let i = 0; i < this.evidenceSlots.length; i++) {
      if (this.evidenceSlots[i].length === 0) {
        return false;
      }
    }
    return true;
  }

  async submit(): Promise<void> {
    if (this.selected.length === 0 || this.busy) {
      return;
    }
    if (!this.allEvidencePlaced()) {
      promptAction.showToast({ message: '先把关键证物放进下方的空位', duration: 1600 });
      return;
    }
    this.busy = true;
    const ending = await this.svc.accuse(this.selected, this.evidenceSlots);
    this.busy = false;
    router.replaceUrl({ url: 'pages/EndingPage', params: { ending: ending } });
  }

  build() {
    Column() {
      Header({ title: '指认', sub: '先选主谋与帮凶，再填入关键证物' })

      Scroll() {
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
                  .border({
                    width: 2,
                    color: this.has(this.selected, c.id) ? Ink.red : '#00000000'
                  })
                  .opacity(this.selected.length === 0 || this.has(this.selected, c.id) ? 1 : 0.45)
                Text(c.name)
                  .fontSize(11)
                  .fontColor(this.has(this.selected, c.id) ? Ink.gold : Ink.textDim)
                  .margin({ top: 5 })
                if (this.has(this.selected, c.id)) {
                  Text(this.roleOf(this.selected.indexOf(c.id)))
                    .fontSize(9)
                    .fontColor(this.selected.indexOf(c.id) === 0 ? Ink.gold : Ink.red)
                }
              }
              .width('25%')
              .margin({ top: 10 })
              .onClick(() => this.toggle(c))
            }, (c: Character) => c.id)
          }
          .width('100%')

          Text('最多选两人：第一个是主谋，第二个是帮凶。只选一人也能指认，但结局会不一样。')
            .fontSize(11)
            .fontColor(Ink.textFaint)
            .margin({ top: 8 })
            .width('100%')

          if (this.selected.length > 0) {
            Text('你的指认')
              .fontSize(11)
              .fontColor(Ink.textFaint)
              .margin({ top: 18 })
              .width('100%')
            Row({ space: 10 }) {
              ForEach(this.selected, (id: string, index: number) => {
                Row() {
                  Image(charOf(id).avatar)
                    .width(36)
                    .height(36)
                    .borderRadius(18)
                    .backgroundColor(Ink.paper)
                  Column() {
                    Text(charOf(id).name)
                      .fontSize(12)
                      .fontColor(Ink.text)
                    Text(this.roleOf(index))
                      .fontSize(9)
                      .fontColor(index === 0 ? Ink.gold : Ink.red)
                      .margin({ top: 2 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 8 })
                }
                .padding(10)
                .borderRadius(Metrics.radiusSmall)
                .backgroundColor(Ink.panel)
                .border({ width: 1, color: Ink.line })
              }, (id: string) => id)
            }
            .width('100%')
          }

          Text('关键证物')
            .fontSize(11)
            .fontColor(Ink.textFaint)
            .margin({ top: 20 })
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
                  .width(78)
                  .padding(6)
                  .borderRadius(Metrics.radiusSmall)
                  .backgroundColor(Ink.panel)
                  .border({
                    width: 1,
                    color: this.has(this.evidenceSlots, e.id) ? Ink.gold : Ink.line
                  })
                  .opacity(this.has(this.evidenceSlots, e.id) ? 0.55 : 1)
                  .onClick(() => this.fillSlot(e.id))
                }, (e: Evidence) => e.id)
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .margin({ top: 8 })
          }

          if (this.selected.length > 0) {
            Text('把关键证物填进下方的空位')
              .fontSize(11)
              .fontColor(Ink.textFaint)
              .margin({ top: 18 })
              .width('100%')
            Row({ space: 12 }) {
              ForEach(this.evidenceSlots, (eid: string, index: number) => {
                Column() {
                  if (this.slotEvidence(index) !== undefined) {
                    Image(this.slotImage(index))
                      .width(46)
                      .height(46)
                      .objectFit(ImageFit.Contain)
                    Text(this.slotName(index))
                      .fontSize(10)
                      .fontColor(Ink.gold)
                      .margin({ top: 4 })
                  } else {
                    Text('空')
                      .fontSize(20)
                      .fontColor(Ink.textFaint)
                    Text(this.slotRole(index))
                      .fontSize(9)
                      .fontColor(Ink.textDim)
                      .margin({ top: 4 })
                  }
                }
                .width(118)
                .height(118)
                .justifyContent(FlexAlign.Center)
                .borderRadius(Metrics.radiusSmall)
                .backgroundColor(Ink.panel)
                .border({
                  width: 1,
                  color: this.slotEvidence(index) !== undefined ? Ink.gold : Ink.line,
                  style: BorderStyle.Dashed
                })
                .onClick(() => this.clearSlot(index))
              }, (eid: string, index: number) => `${index}-${eid}`)
            }
            .width('100%')
            .margin({ top: 10 })

            Text(this.allEvidencePlaced() ? '关键证物已填好，可以得出结论' : '点击上方证物，依次填入空位；点击已填证物可清除')
              .fontSize(11)
              .fontColor(this.allEvidencePlaced() ? Ink.gold : Ink.textFaint)
              .margin({ top: 6 })
              .width('100%')
          }
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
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
        usable: this.allEvidencePlaced(),
        onTap: () => this.submit()
      })
      .margin({ left: Metrics.pad, right: Metrics.pad, bottom: 14 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
