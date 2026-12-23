import { describe, expect, it } from '@ohos/hypium';
import { CLAIMS, EVIDENCES, ENDINGS, isSilencedBy, presentLine, rebuttalLine } from '../../../main/ets/model/CaseData';
import { canAccuse, conflicts, judge, keyConfrontCount, place } from '../../../main/ets/domain/CaseEngine';
import { GameState } from '../../../main/ets/model/Types';

export default function caseEngineTest() {
  describe('CaseEngine', () => {
    it('手电与保安证词构成矛盾', 0, () => {
      const s = new GameState();
      s.flags.push('talk:guard:0');
      s.clues.push('e_torch');
      place(s, 'g2', 1, 'entrance');
      const list = conflicts(s);
      expect(list.some((c) => c.id === 'x_torch')).assertTrue();
    });

    it('空白格不放证词就没有矛盾', 0, () => {
      const s = new GameState();
      s.clues.push('e_torch');
      expect(conflicts(s).length).assertEqual(0);
    });

    it('证词摆错时段不触发矛盾', 0, () => {
      const s = new GameState();
      s.clues.push('e_torch');
      place(s, 'g2', 0, 'entrance');
      expect(conflicts(s).some((c) => c.id === 'x_torch')).assertFalse();
    });

    it('同一人同一时段两个房间判为冲突', 0, () => {
      const s = new GameState();
      s.clues.push('e_torch');
      place(s, 'g2', 1, 'entrance');
      place(s, 'g4', 1, 'stacks');
      const list = conflicts(s);
      expect(list.some((c) => c.id === 'x_dup_guard_1')).assertTrue();
    });

    it('凶手与共犯都指认才是真相', 0, () => {
      expect(judge(['guard', 'librarian'])).assertEqual('truth');
      expect(judge(['guard'])).assertEqual('normal_a');
      expect(judge(['librarian'])).assertEqual('normal_b');
      expect(judge(['painter'])).assertEqual('bad');
      expect(judge(['guard', 'painter'])).assertEqual('bad');
    });

    it('关键线索确实存在于数据表', 0, () => {
      expect(EVIDENCES.length >= 6).assertTrue();
      expect(CLAIMS.length >= 12).assertTrue();
      expect(ENDINGS.length).assertEqual(4);
    });

    it('关键证物能让凶手和共犯无话可说', 0, () => {
      expect(isSilencedBy('guard', 'e_torch')).assertTrue();
      expect(isSilencedBy('librarian', 'e_cctv')).assertTrue();
      expect(isSilencedBy('painter', 'e_torch')).assertFalse();
    });

    it('指认需要至少4件证物和2条关键对质', 0, () => {
      const s = new GameState();
      s.clues = ['e_torch', 'e_sheet', 'e_cctv', 'e_ledger'];
      s.confronted = ['x_torch'];
      expect(keyConfrontCount(s)).assertEqual(1);
      expect(canAccuse(s)).assertFalse();
      s.confronted = ['x_torch', 'x_sheet'];
      expect(keyConfrontCount(s)).assertEqual(2);
      expect(canAccuse(s)).assertTrue();
    });

    it('无效证物出示使用自然对话而非通用反应', 0, () => {
      const line = presentLine('painter', 'e_cctv');
      expect(line.indexOf('脸上没有变化')).assertEqual(-1);
      expect(line.indexOf('监控主机') >= 0).assertTrue();
      expect(line.indexOf('？')).assertEqual(-1);
      expect(rebuttalLine('guard').indexOf('？')).assertEqual(-1);
      expect(rebuttalLine('librarian').indexOf('？')).assertEqual(-1);
    });

    it('按选择顺序与关键证物判断结局', 0, () => {
      expect(judge(['guard', 'librarian'], ['e_torch', 'e_cctv'])).assertEqual('truth');
      expect(judge(['librarian', 'guard'], ['e_cctv', 'e_torch'])).assertEqual('bad');
      expect(judge(['guard'], ['e_torch'])).assertEqual('normal_a');
      expect(judge(['librarian'], ['e_cctv'])).assertEqual('normal_b');
      expect(judge(['guard', 'librarian'], ['e_cctv', 'e_torch'])).assertEqual('bad');
    });
  });
}
