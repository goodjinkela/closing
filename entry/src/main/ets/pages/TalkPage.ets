import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { charOf, CLAIMS, EVIDENCES, claimQuestion, evidenceById, isSilencedBy } from '../model/CaseData';
import { Claim, Evidence } from '../model/Types';
import { GameService } from '../service/GameService';
import { claimAvailable, isKnown } from '../domain/CaseEngine';
import { Ink, Metrics } from '../common/Theme';
import { Header, PrimaryBtn, TagChip } from '../component/Widgets';

interface TalkParams {
  who: string;
  slot: number;
  present?: string;
}

@Entry
@Component
struct TalkPage {
  @State who: string = 'guard';
  @State line: string = '';
  @State claims: Claim[] = [];
  @State questions: Claim[] = [];
  @State knownIds: string[] = [];
  @State activeId: string = '';
  @State evidences: Evidence[] = [];
  @State selectedEvidence: string = '';
  @State note: string = '';
  @State silenced: boolean = false;
  @State draggingId: string = '';
  @State hit: boolean = false;
  @State ready: boolean = false;
  @State currentSlot: number = 0;
  @State actions: number = 3;
  private svc: GameService = GameService.get();

  resolveEvidenceId(raw: string): string {
    if (evidenceById(raw) !== undefined) {
      return raw;
    }
    if (raw.indexOf('{') >= 0) {
      try {
        const obj = JSON.parse(raw) as Record<string, string>;
        const keys = ['extraInfo', 'extrainfo', 'id'];
        for (let i = 0; i < keys.length; i++) {
          const value = obj[keys[i]];
          if (value !== undefined && evidenceById(value) !== undefined) {
            return value;
          }
        }
      } catch (e) {
        // 忽略非 JSON 的拖动参数
      }
    }
    return '';
  }

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as TalkParams;
    this.who = params.who;
    await this.svc.init(getContext(this) as common.UIAbilityContext);
    this.refresh();
    this.line = charOf(this.who).desc;
    this.note = '先点下面的问题，他的回答会显示在这里。';
    const present = params.present;
    if (present !== undefined && present.length > 0) {
      await this.present(present);
    }
    this.ready = true;
  }

  slotLabel(slot: number): string {
    if (slot === 0) {
      return '21:00';
    }
    if (slot === 1) {
      return '23:00';
    }
    return '01:00';
  }

  async choose(c: Claim): Promise<void> {
    const res = await this.svc.askClaim(c.id);
    if (res.ok) {
      this.line = c.text;
      this.note = `${this.slotLabel(c.slot)} · ${c.tag}`;
      this.activeId = c.id;
      this.refresh();
    } else {
      this.line = res.message;
    }
  }

  async present(evidenceId: string): Promise<void> {
    const id = this.resolveEvidenceId(evidenceId);
    if (id.length === 0) {
      return;
    }
    const text = await this.svc.presentEvidence(this.who, id);
    this.line = text;
    const e = evidenceById(id);
    this.note = `出示：${e === undefined ? '证物' : e.name}`;
    this.silenced = isSilencedBy(this.who, id);
    this.hit = true;
    setTimeout(() => {
      this.hit = false;
    }, 220);
    this.refresh();
  }

  refreshKnown(): void {
    this.refresh();
  }

  refresh(): void {
    const state = this.svc.state;
    this.currentSlot = state.slot;
    this.actions = state.actions;
    this.evidences = EVIDENCES.filter((e: Evidence) => state.hasClue(e.id));
    this.questions = CLAIMS.filter((c: Claim) => {
      if (c.who !== this.who) {
        return false;
      }
      if (c.secret) {
        return claimAvailable(state, c);
      }
      return c.slot === state.slot;
    });
    const known = CLAIMS.filter((c: Claim) => c.who === this.who && isKnown(state, c));
    this.claims = known;
    const ids: string[] = [];
    known.forEach((c: Claim) => {
      ids.push(c.id);
    });
    this.knownIds = ids;
  }

  build() {
    Column() {
      Header({ title: charOf(this.who).name, sub: charOf(this.who).role })

      Scroll() {
        Column() {
          Text(`${this.slotLabel(this.currentSlot)} · 行动 ${this.actions}/3`)
            .fontSize(12)
            .fontColor(Ink.gold)
            .width('100%')
            .margin({ bottom: 8 })
          Column() {
            Image(charOf(this.who).avatar)
              .width(104)
              .height(104)
              .borderRadius(52)
              .backgroundColor(Ink.paper)
              .border({ width: 2, color: this.silenced ? Ink.red : Ink.gold })
            Text(charOf(this.who).name)
              .fontSize(15)
              .fontColor(Ink.text)
              .margin({ top: 8 })
            Text('按住下方证物拖到此处，或直接点证物出示')
              .fontSize(12)
              .fontColor(Ink.textDim)
              .margin({ top: 4 })
          }
          .width('100%')
          .padding({ top: 14, bottom: 14 })
          .borderRadius(Metrics.radius)
          .backgroundColor(Ink.panel)
          .border({ width: 1, color: this.silenced ? Ink.red : Ink.line })
          .scale({ x: this.hit ? 1.03 : 1, y: this.hit ? 1.03 : 1 })
          .animation({ duration: 160 })
          .onDrop((event: DragEvent, extraParams?: string) => {
            const raw = extraParams === undefined ? '' : extraParams;
            const id = this.resolveEvidenceId(raw);
            const finalId = id.length > 0 ? id : this.draggingId;
            if (finalId.length > 0) {
              this.present(finalId);
            }
          })

          Text(this.line)
            .fontSize(15)
            .lineHeight(26)
            .fontColor(Ink.text)
            .margin({ top: 14 })
            .width('100%')
            .padding(12)
            .borderRadius(Metrics.radiusSmall)
            .backgroundColor(Ink.panelSoft)
            .opacity(this.ready ? 1 : 0)
            .translate({ y: this.ready ? 0 : 10 })
            .animation({ duration: 260 })

          if (this.note.length > 0) {
            Text(this.note)
              .fontSize(12)
              .fontColor(Ink.gold)
              .margin({ top: 8 })
              .width('100%')
          }

          Text('你可以问')
            .fontSize(12)
            .fontColor(Ink.textFaint)
            .margin({ top: 16 })
            .width('100%')
          ForEach(this.questions, (c: Claim) => {
            Row() {
              Column() {
                Text(claimQuestion(c))
                  .fontSize(14)
                  .lineHeight(22)
                  .fontColor(Ink.ink)
                  .width('100%')
                Row() {
                  TagChip({ label: c.tag, tone: 0 })
                  Text(this.slotLabel(c.slot))
                    .fontSize(12)
                    .fontColor(Ink.inkSoft)
                    .margin({ left: 8 })
                }
                .margin({ top: 6 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text(this.knownIds.indexOf(c.id) >= 0 ? '已问' : '问')
                .fontSize(12)
                .fontColor(this.knownIds.indexOf(c.id) >= 0 ? Ink.textFaint : Ink.gold)
                .margin({ left: 10 })
            }
            .padding(11)
            .borderRadius(Metrics.radiusSmall)
            .backgroundColor(this.activeId === c.id ? '#EFE5D2' : Ink.paper)
            .margin({ top: 8 })
            .onClick(() => this.choose(c))
          }, (c: Claim) => c.id)

          if (this.questions.length === 0) {
            Text('他没有什么可说的。')
              .fontSize(13)
              .fontColor(Ink.textFaint)
              .margin({ top: 10 })
              .width('100%')
          }

          Text(this.silenced ? '证物已让他无话可说。' : '')
            .fontSize(12)
            .fontColor(Ink.gold)
            .margin({ top: 12 })
            .width('100%')
        }
        .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
        .opacity(this.ready ? 1 : 0)
        .translate({ y: this.ready ? 0 : 14 })
        .animation({ duration: 240 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      Column() {
          Text('你手里的证物')
            .fontSize(12)
          .fontColor(Ink.textFaint)
          .width('100%')
        if (this.evidences.length === 0) {
          Text('还没有证物。先去房间搜查。')
            .fontSize(12)
            .fontColor(Ink.textFaint)
            .margin({ top: 6 })
            .width('100%')
        } else {
          Scroll() {
            Row({ space: 0 }) {
            ForEach(this.evidences, (e: Evidence) => {
              Column() {
                Image(e.image)
                  .width(50)
                  .height(50)
                  .objectFit(ImageFit.Contain)
                  .draggable(true)
                  .onDragStart((event: DragEvent, extraParams?: string) => {
                    this.draggingId = e.id;
                    const info: DragItemInfo = { extraInfo: e.id };
                    return info;
                  })
                  .onDragEnd(() => {
                    this.draggingId = '';
                  })
                Text(e.name)
                  .fontSize(12)
                  .fontColor(Ink.text)
                  .margin({ top: 2 })
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width(76)
              .padding(4)
              .margin({ right: 4, bottom: 4 })
              .borderRadius(Metrics.radiusSmall)
              .backgroundColor(Ink.panel)
              .border({ width: 1, color: this.selectedEvidence === e.id ? Ink.gold : Ink.line })
              .onClick(() => {
                this.selectedEvidence = e.id;
                this.present(e.id);
              })
              .draggable(true)
              .onDragStart((event: DragEvent, extraParams?: string) => {
                this.draggingId = e.id;
                const info: DragItemInfo = { extraInfo: e.id };
                return info;
              })
              .onDragEnd(() => {
                this.draggingId = '';
              })
              .gesture(
                PanGesture({ fingers: 1, direction: PanDirection.Up, distance: 16 })
                  .onActionStart(() => {
                    this.draggingId = e.id;
                  })
                  .onActionEnd(() => {
                    this.draggingId = '';
                    this.present(e.id);
                  })
              )
            }, (e: Evidence) => e.id)
            }
            .padding({ right: 6 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(86)
          .edgeEffect(EdgeEffect.Spring)
          .margin({ top: 4 })
        }
      }
      .padding({ left: Metrics.pad, right: Metrics.pad, bottom: 8 })
      .width('100%')

      PrimaryBtn({
        label: this.silenced ? '他没有话说了 · 返回地图' : '回到平面图',
        onTap: () => router.back()
      })
      .margin({ left: Metrics.pad, right: Metrics.pad, bottom: 14 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Ink.bg)
  }
}
